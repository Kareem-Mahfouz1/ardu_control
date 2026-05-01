import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:bluetooth_serial_android/bluetooth_serial_android.dart';

/// Represents battery voltage and charge percentage from Arduino.
@immutable
class BatteryStatus {
  const BatteryStatus({required this.voltage, required this.percent});

  final double voltage;
  final int percent;
}

/// Usage (Stage 2):
/// 1) Obtain from inherited scope/provider in widget tree.
/// 2) Start/refresh discovery: `await bt.refreshScan();`
/// 3) Connect to a device from `scanResults`.
/// 4) Send single-char commands via `sendCommand('F')`.
/// 5) Listen to `incomingData` for Arduino lines.
class BtService {
  BtService();
  static const MethodChannel _systemChannel = MethodChannel(
    'ardu_control/system',
  );

  final StreamController<BluetoothDevice> _scanResultsController =
      StreamController<BluetoothDevice>.broadcast();
  final StreamController<String> _incomingDataController =
      StreamController<String>.broadcast();

  /// Emits discovered devices during each scan pass.
  Stream<BluetoothDevice> get scanResults => _scanResultsController.stream;

  /// Emits line-based incoming data from Arduino.
  Stream<String> get incomingData => _incomingDataController.stream;

  /// True only while an active RFCOMM connection exists.
  final ValueNotifier<bool> isConnected = ValueNotifier<bool>(false);

  /// High-level connection status for UI state labels.
  final ValueNotifier<BtConnectionStatus> connectionStatus =
      ValueNotifier<BtConnectionStatus>(BtConnectionStatus.notConnected);

  /// True while a discovery pass is running.
  final ValueNotifier<bool> isScanning = ValueNotifier<bool>(false);

  /// Latest discovered devices from the current scan pass.
  final ValueNotifier<List<BluetoothDevice>> discoveredDevices =
      ValueNotifier<List<BluetoothDevice>>(<BluetoothDevice>[]);

  /// Currently connected Bluetooth device (if any).
  final ValueNotifier<BluetoothDevice?> connectedDevice =
      ValueNotifier<BluetoothDevice?>(null);

  /// Latest battery status from Arduino BATT: lines.
  final ValueNotifier<BatteryStatus?> batteryStatus =
      ValueNotifier<BatteryStatus?>(null);

  Timer? _readTimer;
  bool _isReadInFlight = false;

  /// Scans and emits discovered devices.
  Future<void> refreshScan() async {
    isScanning.value = true;
    discoveredDevices.value = <BluetoothDevice>[];

    try {
      final bool ready = await _ensureBluetoothReady();
      if (!ready) return;

      final List<BluetoothDevice> foundDevices = <BluetoothDevice>[];
      final Set<String> emittedAddresses = <String>{};

      Future<void> appendDevices(List<Map<String, String>> rawDevices) async {
        for (final Map<String, String> raw in rawDevices) {
          final String? address = raw['address'];
          if (address == null || address.isEmpty) continue;
          if (!emittedAddresses.add(address)) continue;

          final BluetoothDevice device = BluetoothDevice(
            name: raw['name']?.trim().isEmpty ?? true
                ? 'Unknown Device'
                : raw['name']!.trim(),
            address: address,
          );

          foundDevices.add(device);
          discoveredDevices.value = List<BluetoothDevice>.unmodifiable(
            foundDevices,
          );
          _scanResultsController.add(device);
        }
      }

      // Always include bonded devices (HC-05 is often not discoverable).
      try {
        final List<Map<String, String>> pairedDevices =
            await FlutterBluetoothSerial.getPairedDevices();
        await appendDevices(pairedDevices);
      } catch (_) {
        // Keep scanning flow alive.
      }

      // Then try active discovery for nearby unpaired devices.
      try {
        final List<Map<String, String>> discoveredRaw =
            await FlutterBluetoothSerial.scanDevices();
        await appendDevices(discoveredRaw);
      } catch (_) {
        // Some devices/ROMs may fail discovery. Paired devices are still shown.
      }
    } catch (_) {
      // Silent by design for Stage 2 service API.
    } finally {
      isScanning.value = false;
    }
  }

  /// Connects to a target HC-05/Classic Bluetooth device.
  ///
  /// Returns `true` when a connection is established.
  Future<bool> connect(BluetoothDevice device) async {
    connectionStatus.value = BtConnectionStatus.connecting;

    try {
      final bool ready = await _ensureBluetoothReady();
      if (!ready) {
        connectionStatus.value = BtConnectionStatus.notConnected;
        return false;
      }

      if (isConnected.value) {
        await disconnect();
        connectionStatus.value = BtConnectionStatus.connecting;
      }

      final bool ok = await FlutterBluetoothSerial.connect(
        device.address,
        timeoutMs: 6000,
      );
      if (!ok) {
        connectionStatus.value = BtConnectionStatus.notConnected;
        return false;
      }

      connectedDevice.value = device;
      isConnected.value = true;
      connectionStatus.value = BtConnectionStatus.connected;
      _startIncomingReader();
      return true;
    } catch (_) {
      _handleConnectionLoss();
      return false;
    }
  }

  /// Disconnects from active Bluetooth connection.
  Future<void> disconnect() async {
    _stopIncomingReader();

    try {
      await FlutterBluetoothSerial.disconnect();
    } catch (_) {
      // Ignore transport-level disconnect errors.
    } finally {
      connectedDevice.value = null;
      isConnected.value = false;
      connectionStatus.value = BtConnectionStatus.notConnected;
    }
  }

  /// Sends a single ASCII command character.
  ///
  /// Silently fails when not connected or when input is invalid.
  Future<void> sendCommand(String char) async {
    if (!isConnected.value) return;
    if (char.length != 1) return;
    if (char.codeUnitAt(0) > 0x7F) return;

    try {
      await FlutterBluetoothSerial.write(char);
    } catch (_) {
      _handleConnectionLoss();
    }
  }

  Future<bool> _ensureBluetoothReady() async {
    bool granted = false;
    for (int attempt = 0; attempt < 3; attempt++) {
      granted = await FlutterBluetoothSerial.ensurePermissions();
      if (granted) break;
      await Future<void>.delayed(const Duration(milliseconds: 450));
    }
    if (!granted) return false;

    try {
      final bool? enabled = await _systemChannel.invokeMethod<bool>(
        'ensureBluetoothEnabled',
      );
      return enabled ?? false;
    } on PlatformException {
      return false;
    }
  }

  void _startIncomingReader() {
    _stopIncomingReader();

    _readTimer = Timer.periodic(const Duration(milliseconds: 120), (_) async {
      if (!isConnected.value || _isReadInFlight) return;

      _isReadInFlight = true;
      try {
        final String? line = await FlutterBluetoothSerial.readLine('\n');
        if (line != null) {
          // Check for battery status line: BATT:{voltage},{percent}
          if (line.startsWith('BATT:')) {
            _parseBatteryLine(line);
            // Do not emit battery lines to terminal stream
          } else {
            // Emit all other lines to terminal
            _incomingDataController.add(line);
          }
        }
      } on PlatformException {
        _handleConnectionLoss();
      } catch (_) {
        _handleConnectionLoss();
      } finally {
        _isReadInFlight = false;
      }
    });
  }

  void _parseBatteryLine(String line) {
    try {
      // Format: BATT:{voltage},{percent}
      // Example: BATT:11.4,73
      final String content = line.substring(5); // Remove "BATT:"
      final List<String> parts = content.split(',');
      if (parts.length != 2) return;

      final double voltage = double.parse(parts[0].trim());
      final int percent = int.parse(parts[1].trim());

      batteryStatus.value = BatteryStatus(voltage: voltage, percent: percent);
    } catch (_) {
      // Silently ignore malformed battery lines
    }
  }

  void _stopIncomingReader() {
    _readTimer?.cancel();
    _readTimer = null;
    _isReadInFlight = false;
  }

  void _handleConnectionLoss() {
    _stopIncomingReader();
    connectedDevice.value = null;
    isConnected.value = false;
    connectionStatus.value = BtConnectionStatus.notConnected;
  }

  /// Optional cleanup hook for tests/app shutdown.
  Future<void> dispose() async {
    await disconnect();
    await _scanResultsController.close();
    await _incomingDataController.close();
    isConnected.dispose();
    connectionStatus.dispose();
    isScanning.dispose();
    discoveredDevices.dispose();
    connectedDevice.dispose();
    batteryStatus.dispose();
  }
}

enum BtConnectionStatus { connecting, connected, notConnected }

/// Simple app-level Bluetooth device model used by the service streams.
@immutable
class BluetoothDevice {
  const BluetoothDevice({required this.name, required this.address});

  final String name;
  final String address;

  @override
  String toString() => '$name ($address)';
}
