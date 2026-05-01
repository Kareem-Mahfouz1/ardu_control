import 'package:flutter/material.dart';

import '../core/app_settings.dart';
import '../core/bt_scope.dart';
import '../core/theme.dart';
import '../services/bluetooth_service.dart';
import '../widgets/battery_indicator.dart';
import '../widgets/control_panel.dart';
import '../widgets/connection_drawer.dart';
import 'settings_screen.dart';
import '../widgets/terminal_drawer.dart';

/// Stage 3 main shell with custom top bar and side drawers.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late BtService _bt;
  BtService? _boundBt;
  BtConnectionStatus? _previousStatus;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentMode = 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final BtService provided = BtScope.of(context);
    if (_boundBt != provided) {
      _boundBt?.connectionStatus.removeListener(_onConnectionStatusChanged);
      _boundBt = provided;
      _bt = provided;
      _previousStatus = _bt.connectionStatus.value;
      _bt.connectionStatus.addListener(_onConnectionStatusChanged);
    }
  }

  @override
  void dispose() {
    _boundBt?.connectionStatus.removeListener(_onConnectionStatusChanged);
    super.dispose();
  }

  void _onConnectionStatusChanged() {
    final BtConnectionStatus status = _bt.connectionStatus.value;
    if (_previousStatus == status || !mounted) return;

    String? message;
    if (status == BtConnectionStatus.connected) {
      message = 'Connected to ${_bt.connectedDevice.value?.name ?? 'device'}';
    } else if (status == BtConnectionStatus.notConnected &&
        _previousStatus == BtConnectionStatus.connected) {
      message = 'Bluetooth connection lost';
    }

    _previousStatus = status;

    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
    }
  }

  void _closeDrawersIfOpen() {
    final ScaffoldState? scaffold = _scaffoldKey.currentState;
    if (scaffold == null) return;
    if (scaffold.isDrawerOpen || scaffold.isEndDrawerOpen) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _setMode(int mode) async {
    _closeDrawersIfOpen();

    setState(() {
      _currentMode = mode;
    });

    // Get the mode command from AppSettings (1-indexed to 0-indexed)
    final String command = AppSettings.instance.modeCmds[mode - 1];
    await _bt.sendCommand(command);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: const ConnectionDrawer(),
      endDrawer: const TerminalDrawer(),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _TopBar(
              currentMode: _currentMode,
              bt: _bt,
              onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
              onSettingsTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => const SettingsScreen(),
                  ),
                );
              },
              onTerminalTap: () => _scaffoldKey.currentState?.openEndDrawer(),
              onModeSelected: _setMode,
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ValueListenableBuilder<bool>(
                valueListenable: _bt.isConnected,
                builder: (BuildContext context, bool connected, _) {
                  return ControlPanel(
                    key: const ValueKey<String>('main-control-panel'),
                    currentMode: _currentMode,
                    isConnected: connected,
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

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.currentMode,
    required this.bt,
    required this.onMenuTap,
    required this.onSettingsTap,
    required this.onTerminalTap,
    required this.onModeSelected,
  });

  final int currentMode;
  final BtService bt;
  final VoidCallback onMenuTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onTerminalTap;
  final ValueChanged<int> onModeSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 8, 10, 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: onMenuTap,
            icon: const Icon(Icons.menu),
            color: AppColors.textPrimary,
            tooltip: 'Open connection panel',
          ),
          Expanded(
            child: AnimatedBuilder(
              animation: AppSettings.instance,
              builder: (BuildContext context, _) {
                final AppSettings settings = AppSettings.instance;
                return ValueListenableBuilder<BtConnectionStatus>(
                  valueListenable: bt.connectionStatus,
                  builder:
                      (BuildContext context, BtConnectionStatus status, _) {
                        return ValueListenableBuilder<BluetoothDevice?>(
                          valueListenable: bt.connectedDevice,
                          builder:
                              (
                                BuildContext context,
                                BluetoothDevice? device,
                                _,
                              ) {
                                final Color statusColor = switch (status) {
                                  BtConnectionStatus.connected => Colors.green,
                                  BtConnectionStatus.connecting =>
                                    Colors.orange,
                                  BtConnectionStatus.notConnected => Colors.red,
                                };

                                final String statusLabel = switch (status) {
                                  BtConnectionStatus.connected => 'Connected',
                                  BtConnectionStatus.connecting => 'Connecting',
                                  BtConnectionStatus.notConnected =>
                                    'Not connected',
                                };

                                final String deviceName =
                                    device?.name ?? 'No device selected';

                                return Row(
                                  children: <Widget>[
                                    _ConnectionDot(
                                      bt: bt,
                                      baseColor: statusColor,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        '$statusLabel • $deviceName',
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 13,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    ValueListenableBuilder<BatteryStatus?>(
                                      valueListenable: bt.batteryStatus,
                                      builder:
                                          (
                                            BuildContext context,
                                            BatteryStatus? battStatus,
                                            _,
                                          ) {
                                            return BatteryIndicator(
                                              status: battStatus,
                                            );
                                          },
                                    ),
                                    const SizedBox(width: 8),
                                    const SizedBox(width: 4),
                                    _ModeTab(
                                      label: settings.modeNames[0],
                                      isSelected: currentMode == 1,
                                      onTap: () => onModeSelected(1),
                                    ),
                                    const SizedBox(width: 6),
                                    _ModeTab(
                                      label: settings.modeNames[1],
                                      isSelected: currentMode == 2,
                                      onTap: () => onModeSelected(2),
                                    ),
                                    const SizedBox(width: 6),
                                    _ModeTab(
                                      label: settings.modeNames[2],
                                      isSelected: currentMode == 3,
                                      onTap: () => onModeSelected(3),
                                    ),
                                  ],
                                );
                              },
                        );
                      },
                );
              },
            ),
          ),

          IconButton(
            onPressed: onSettingsTap,
            icon: const Icon(Icons.settings),
            color: AppColors.textPrimary,
            tooltip: 'Open settings',
          ),
          IconButton(
            onPressed: onTerminalTap,
            icon: const Icon(Icons.terminal),
            color: AppColors.textPrimary,
            tooltip: 'Open terminal panel',
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color accentColor = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? accentColor : AppColors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.textOnAccent : AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ConnectionDot extends StatefulWidget {
  const _ConnectionDot({required this.bt, required this.baseColor});

  final BtService bt;
  final Color baseColor;

  @override
  State<_ConnectionDot> createState() => _ConnectionDotState();
}

class _ConnectionDotState extends State<_ConnectionDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scale = Tween<double>(begin: 1.0, end: 1.28).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    widget.bt.isScanning.addListener(_handleScanStateChanged);
    _handleScanStateChanged();
  }

  @override
  void didUpdateWidget(covariant _ConnectionDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bt != widget.bt) {
      oldWidget.bt.isScanning.removeListener(_handleScanStateChanged);
      widget.bt.isScanning.addListener(_handleScanStateChanged);
      _handleScanStateChanged();
    }
  }

  @override
  void dispose() {
    widget.bt.isScanning.removeListener(_handleScanStateChanged);
    _pulseController.dispose();
    super.dispose();
  }

  void _handleScanStateChanged() {
    if (widget.bt.isScanning.value) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scale,
      builder: (BuildContext context, Widget? child) {
        final bool scanning = widget.bt.isScanning.value;
        return Transform.scale(
          scale: scanning ? _scale.value : 1.0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: widget.baseColor,
              shape: BoxShape.circle,
              boxShadow: scanning
                  ? <BoxShadow>[
                      BoxShadow(
                        color: widget.baseColor.withValues(alpha: 0.5),
                        blurRadius: 7,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
          ),
        );
      },
    );
  }
}
