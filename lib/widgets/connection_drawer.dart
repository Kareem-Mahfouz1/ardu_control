import 'package:flutter/material.dart';

import '../core/bt_scope.dart';
import '../core/theme.dart';
import '../services/bluetooth_service.dart';

/// Left-side drawer used for Bluetooth connection controls.
class ConnectionDrawer extends StatefulWidget {
  const ConnectionDrawer({super.key});

  static const double kWidth = 280;

  @override
  State<ConnectionDrawer> createState() => _ConnectionDrawerState();
}

class _ConnectionDrawerState extends State<ConnectionDrawer> {
  bool _isConnecting = false;
  String? _pendingAddress;

  Future<void> _handleDeviceTap(BtService bt, BluetoothDevice device) async {
    if (_isConnecting) return;

    setState(() {
      _isConnecting = true;
      _pendingAddress = device.address;
    });

    try {
      await bt.connect(device);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isConnecting = false;
          _pendingAddress = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final BtService bt = BtScope.of(context);

    return Drawer(
      width: ConnectionDrawer.kWidth,
      backgroundColor: const Color(0xFF050505),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 6),
              child: Text(
                'Connection',
                style: AppColors.terminalTextStyle.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
            const Divider(height: 1, color: Color(0x2232D7E2)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: ValueListenableBuilder<BtConnectionStatus>(
                valueListenable: bt.connectionStatus,
                builder: (BuildContext context, BtConnectionStatus status, _) {
                  final String statusText = switch (status) {
                    BtConnectionStatus.connected => 'Connected',
                    BtConnectionStatus.connecting => 'Connecting',
                    BtConnectionStatus.notConnected => 'Not connected',
                  };

                  final Color statusColor = switch (status) {
                    BtConnectionStatus.connected => Colors.green,
                    BtConnectionStatus.connecting => Colors.orange,
                    BtConnectionStatus.notConnected => Colors.red,
                  };

                  return Row(
                    children: <Widget>[
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        statusText,
                        style: AppColors.terminalTextStyle.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: bt.isScanning,
              builder: (BuildContext context, bool scanning, _) {
                if (!scanning) return const SizedBox.shrink();
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: LinearProgressIndicator(),
                );
              },
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ValueListenableBuilder<List<BluetoothDevice>>(
                valueListenable: bt.discoveredDevices,
                builder:
                    (BuildContext context, List<BluetoothDevice> devices, _) {
                      if (devices.isEmpty) {
                        return Center(
                          child: Text(
                            'No devices found',
                            style: AppColors.terminalTextStyle.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        );
                      }

                      return ValueListenableBuilder<BluetoothDevice?>(
                        valueListenable: bt.connectedDevice,
                        builder:
                            (
                              BuildContext context,
                              BluetoothDevice? connected,
                              _,
                            ) {
                              return ListView.separated(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                itemCount: devices.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 6),
                                itemBuilder: (BuildContext context, int index) {
                                  final BluetoothDevice device = devices[index];
                                  final bool isActive =
                                      connected?.address == device.address;
                                  final bool isPending =
                                      _isConnecting &&
                                      _pendingAddress == device.address;

                                  final Color accentColor = Theme.of(
                                    context,
                                  ).colorScheme.primary;

                                  return Material(
                                    color: isActive
                                        ? accentColor.withValues(alpha: 0.14)
                                        : const Color(0xFF0A0A0A),
                                    borderRadius: BorderRadius.circular(10),
                                    child: ListTile(
                                      dense: true,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      title: Text(
                                        device.name,
                                        style: AppColors.terminalTextStyle
                                            .copyWith(
                                              color: isActive
                                                  ? accentColor
                                                  : AppColors.textPrimary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      subtitle: Text(
                                        device.address,
                                        style: AppColors.terminalTextStyle
                                            .copyWith(
                                              color: AppColors.textSecondary,
                                              fontSize: 12,
                                            ),
                                      ),
                                      trailing: isPending
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : null,
                                      onTap: _isConnecting
                                          ? null
                                          : () => _handleDeviceTap(bt, device),
                                    ),
                                  );
                                },
                              );
                            },
                      );
                    },
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: bt.isConnected,
              builder: (BuildContext context, bool connected, _) {
                if (!connected) return const SizedBox.shrink();

                final Color accentColor = Theme.of(context).colorScheme.primary;

                return Padding(
                  padding: const EdgeInsets.all(12),
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: accentColor,
                      side: BorderSide(color: accentColor),
                    ),
                    onPressed: () async {
                      await bt.disconnect();
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    icon: const Icon(Icons.link_off),
                    label: const Text('Disconnect'),
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Builder(
                builder: (BuildContext context) {
                  final Color accentColor = Theme.of(
                    context,
                  ).colorScheme.primary;
                  return ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: accentColor,
                      side: BorderSide(color: accentColor),
                    ),
                    onPressed: _isConnecting ? null : () => bt.refreshScan(),
                    icon: const Icon(Icons.bluetooth_searching),
                    label: const Text('Scan'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
