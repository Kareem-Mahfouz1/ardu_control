import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/app_settings.dart';
import '../core/bt_scope.dart';
import '../core/theme.dart';
import '../services/bluetooth_service.dart';
import 'controls/horizontal_rocker_control.dart';
import 'controls/latch_button.dart';
import 'controls/vertical_rocker_control.dart';

class ControlPanel extends StatefulWidget {
  const ControlPanel({
    super.key,
    required this.currentMode,
    required this.isConnected,
  });

  final int currentMode;
  final bool isConnected;

  @override
  State<ControlPanel> createState() => _ControlPanelState();
}

class _ControlPanelState extends State<ControlPanel> {
  late BtService _bt;
  bool _isLatchOpen = true;
  bool _showQuickButtons = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bt = BtScope.of(context);
  }

  Future<void> _sendMoveCommand(String command) async {
    await _bt.sendCommand(command);
  }

  Future<void> _sendStop() async {
    await _bt.sendCommand(AppSettings.instance.cmdStop);
  }

  Future<void> _setLatch(bool open) async {
    if (_isLatchOpen == open) return;

    setState(() {
      _isLatchOpen = open;
    });

    final String command = open
        ? AppSettings.instance.cmdLatchOpen
        : AppSettings.instance.cmdLatchClose;
    await _bt.sendCommand(command);
  }

  bool get _isDriveMode => widget.currentMode == 1;
  bool get _isAutoMode => widget.currentMode == 3;

  bool get _leftControlsAvailable => !_isAutoMode;
  bool get _rightControlsAvailable => _isDriveMode;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (BuildContext context, _) {
        final AppSettings settings = AppSettings.instance;

        final bool movementEnabled = widget.isConnected;
        final String topCommand = _isDriveMode
            ? settings.cmdForward
            : settings.cmdArmUp;
        final String bottomCommand = _isDriveMode
            ? settings.cmdBackward
            : settings.cmdArmDown;

        return Container(
          margin: EdgeInsets.fromLTRB(10.w, 0, 10.w, 10.h),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned.fill(
                child: Row(
                  children: <Widget>[
                    SizedBox(width: 130.w),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        VerticalRockerControl(
                          width: 170.w,
                          height: 240.h,
                          enabled: movementEnabled,
                          onTopPressed: () {
                            if (_leftControlsAvailable) {
                              _sendMoveCommand(topCommand);
                            }
                          },
                          onBottomPressed: () {
                            if (_leftControlsAvailable) {
                              _sendMoveCommand(bottomCommand);
                            }
                          },
                          onReleased: _sendStop,
                        ),
                      ],
                    ),
                    const Spacer(),
                    Column(
                      children: <Widget>[
                        Expanded(
                          child: Center(
                            child: HorizontalRockerControl(
                              width: 400.w,
                              height: 100.h,
                              enabled: movementEnabled,
                              onLeftPressed: () {
                                if (_rightControlsAvailable) {
                                  _sendMoveCommand(settings.cmdLeft);
                                }
                              },
                              onRightPressed: () {
                                if (_rightControlsAvailable) {
                                  _sendMoveCommand(settings.cmdRight);
                                }
                              },
                              onReleased: _sendStop,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(75, 6.h, 0, 25.h),
                          child: LatchButton(
                            isOpen: _isLatchOpen,
                            onChanged: _setLatch,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(width: 90.w),
                  ],
                ),
              ),
              Positioned(
                bottom: 1.h,
                left: 0,
                right: 100.w,
                child: _QuickTray(
                  actions: settings.quickActions,
                  expanded: _showQuickButtons,
                  onToggle: () {
                    setState(() {
                      _showQuickButtons = !_showQuickButtons;
                    });
                  },
                  onActionTap: _sendMoveCommand,
                  onActionPressDown: _sendMoveCommand,
                  onActionRelease: _sendStop,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuickTray extends StatelessWidget {
  const _QuickTray({
    required this.actions,
    required this.expanded,
    required this.onToggle,
    required this.onActionTap,
    required this.onActionPressDown,
    required this.onActionRelease,
  });

  final List<QuickAction> actions;
  final bool expanded;
  final VoidCallback onToggle;
  final ValueChanged<String> onActionTap;
  final ValueChanged<String> onActionPressDown;
  final VoidCallback onActionRelease;

  @override
  Widget build(BuildContext context) {
    final Color accentColor = Theme.of(context).colorScheme.primary;
    final Color arrowTopBorderColor = accentColor;
    final Color arrowSideBorderColor = accentColor.withValues(alpha: 0.8);
    final Color rowTopBorderColor = accentColor;
    final Color rowSideBorderColor = accentColor.withValues(alpha: 0.8);

    final Widget arrowShell = SizedBox(
      width: 75.w,
      height: 30.h,
      child: _TrapezoidShell(
        topInset: 10.w,
        backgroundColor: AppColors.background.withValues(alpha: 0.9),
        topBorderColor: arrowTopBorderColor,
        sideBorderColor: arrowSideBorderColor,
        topBorderWidth: 1.6.w,
        sideBorderWidth: 1.2.w,
      ),
    );

    final Widget arrowContent = SizedBox(
      width: 75.w,
      height: 35.h,
      child: SizedBox(
        child: IconButton(
          tooltip: expanded ? 'Hide quick buttons' : 'Show quick buttons',
          onPressed: onToggle,
          icon: Icon(
            expanded
                ? Icons.keyboard_arrow_down_rounded
                : Icons.keyboard_arrow_up_rounded,
            size: 30.sp,
            color: accentColor,
          ),
        ),
      ),
    );

    final Widget rowShell = _TrapezoidShell(
      topInset: 24.w,
      backgroundColor: AppColors.background.withValues(alpha: 0.88),
      topBorderColor: rowTopBorderColor,
      sideBorderColor: rowSideBorderColor,
      topBorderWidth: 1.6.w,
      sideBorderWidth: 1.2.w,
      drawShadow: true,
      child: Padding(
        padding: EdgeInsets.fromLTRB(30.w, 8.h, 30.w, 10.h),
        child: _QuickButtonsRow(
          actions: actions,
          onActionTap: onActionTap,
          onActionPressDown: onActionPressDown,
          onActionRelease: onActionRelease,
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Stack(
          alignment: Alignment.center,
          children: <Widget>[arrowShell, arrowContent],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: expanded
              ? Transform.translate(offset: Offset(0, -4.h), child: rowShell)
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _TrapezoidShell extends StatelessWidget {
  const _TrapezoidShell({
    required this.topInset,
    required this.backgroundColor,
    required this.topBorderColor,
    required this.sideBorderColor,
    required this.topBorderWidth,
    required this.sideBorderWidth,
    this.drawShadow = false,
    this.child,
  });

  final double topInset;
  final Color backgroundColor;
  final Color topBorderColor;
  final Color sideBorderColor;
  final double topBorderWidth;
  final double sideBorderWidth;
  final bool drawShadow;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipPath(
          clipper: _BottomWideTrapezoidClipper(topInset: topInset),
          child: Container(color: backgroundColor, child: child),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _TrapezoidBorderPainter(
              topInset: topInset,
              topBorderColor: topBorderColor,
              sideBorderColor: sideBorderColor,
              topBorderWidth: topBorderWidth,
              sideBorderWidth: sideBorderWidth,
              shadowColor: Theme.of(context).colorScheme.primary,
              drawShadow: drawShadow,
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomWideTrapezoidClipper extends CustomClipper<Path> {
  const _BottomWideTrapezoidClipper({required this.topInset});

  final double topInset;

  @override
  Path getClip(Size size) {
    final double inset = topInset.clamp(0, size.width * 0.4);
    final Path path = Path()
      ..moveTo(inset, 0)
      ..lineTo(size.width - inset, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant _BottomWideTrapezoidClipper oldClipper) {
    return oldClipper.topInset != topInset;
  }
}

class _TrapezoidBorderPainter extends CustomPainter {
  const _TrapezoidBorderPainter({
    required this.topInset,
    required this.topBorderColor,
    required this.sideBorderColor,
    required this.topBorderWidth,
    required this.sideBorderWidth,
    required this.shadowColor,
    required this.drawShadow,
  });

  final double topInset;
  final Color topBorderColor;
  final Color sideBorderColor;
  final double topBorderWidth;
  final double sideBorderWidth;
  final Color shadowColor;
  final bool drawShadow;

  @override
  void paint(Canvas canvas, Size size) {
    final double inset = topInset.clamp(0, size.width * 0.4);

    final Path shapePath = Path()
      ..moveTo(inset, 0)
      ..lineTo(size.width - inset, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    if (drawShadow) {
      canvas.drawShadow(
        shapePath,
        shadowColor.withValues(alpha: 0.2),
        14,
        false,
      );
    }

    final Paint topPaint = Paint()
      ..color = topBorderColor
      ..strokeWidth = topBorderWidth
      ..style = PaintingStyle.stroke;

    final Paint sidePaint = Paint()
      ..color = sideBorderColor
      ..strokeWidth = sideBorderWidth
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(inset, 0), Offset(size.width - inset, 0), topPaint);
    canvas.drawLine(Offset(inset, 0), Offset(0, size.height), sidePaint);
    canvas.drawLine(
      Offset(size.width - inset, 0),
      Offset(size.width, size.height),
      sidePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TrapezoidBorderPainter oldDelegate) {
    return oldDelegate.topInset != topInset ||
        oldDelegate.topBorderColor != topBorderColor ||
        oldDelegate.sideBorderColor != sideBorderColor ||
        oldDelegate.topBorderWidth != topBorderWidth ||
        oldDelegate.sideBorderWidth != sideBorderWidth ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.drawShadow != drawShadow;
  }
}

class _QuickButtonsRow extends StatelessWidget {
  const _QuickButtonsRow({
    required this.actions,
    required this.onActionTap,
    required this.onActionPressDown,
    required this.onActionRelease,
  });

  final List<QuickAction> actions;
  final ValueChanged<String> onActionTap;
  final ValueChanged<String> onActionPressDown;
  final VoidCallback onActionRelease;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int index = 0; index < actions.length; index++) ...<Widget>[
          _QuickBtn(
            label: actions[index].label,
            command: actions[index].command,
            color: actions[index].color,
            holdToActivate: actions[index].holdToActivate,
            onTap: () => onActionTap(actions[index].command),
            onPressDown: () => onActionPressDown(actions[index].command),
            onRelease: onActionRelease,
          ),
          if (index != actions.length - 1) SizedBox(width: 10.w),
        ],
      ],
    );
  }
}

class _QuickBtn extends StatelessWidget {
  const _QuickBtn({
    required this.label,
    required this.command,
    required this.color,
    required this.holdToActivate,
    required this.onTap,
    required this.onPressDown,
    required this.onRelease,
  });

  final String label;
  final String command;
  final Color? color;
  final bool holdToActivate;
  final VoidCallback onTap;
  final VoidCallback onPressDown;
  final VoidCallback onRelease;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84.w,
      height: 35.h,
      child: Material(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(9.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(9.r),
          onTap: holdToActivate ? null : onTap,
          onTapDown: holdToActivate ? (_) => onPressDown() : null,
          onTapUp: holdToActivate ? (_) => onRelease() : null,
          onTapCancel: holdToActivate ? onRelease : null,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9.r),
              border: Border.all(
                color: color ?? Theme.of(context).colorScheme.primary,
                width: 1.5.w,
              ),
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w800,
                  color: color ?? Theme.of(context).colorScheme.primary,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
