import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme.dart';

class HorizontalRockerControl extends StatefulWidget {
  const HorizontalRockerControl({
    super.key,
    required this.enabled,
    required this.onLeftPressed,
    required this.onRightPressed,
    required this.onReleased,
    this.width = 0,
    this.height = 0,
  });

  final bool enabled;
  final VoidCallback onLeftPressed;
  final VoidCallback onRightPressed;
  final VoidCallback onReleased;
  final double width;
  final double height;

  @override
  State<HorizontalRockerControl> createState() =>
      _HorizontalRockerControlState();
}

enum _RockerSide { none, left, right }

class _HorizontalRockerControlState extends State<HorizontalRockerControl> {
  _RockerSide _activeSide = _RockerSide.none;

  void _press(_RockerSide side) {
    if (!widget.enabled) return;
    setState(() => _activeSide = side);
    if (side == _RockerSide.left) {
      widget.onLeftPressed();
    } else {
      widget.onRightPressed();
    }
  }

  void _release() {
    if (!widget.enabled) return;
    setState(() => _activeSide = _RockerSide.none);
    widget.onReleased();
  }

  @override
  Widget build(BuildContext context) {
    final Color accentColor = Theme.of(context).colorScheme.primary;
    return Opacity(
      opacity: widget.enabled ? 1 : 0.3,
      child: Container(
        width: widget.width == 0 ? 300.w : widget.width,
        height: widget.height == 0 ? 118.h : widget.height,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(60.r),
          border: Border.all(color: accentColor, width: 2.w),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: accentColor.withValues(alpha: 0.2),
              blurRadius: 14,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _RockerHalf(
                icon: Icons.keyboard_arrow_left,
                isActive: _activeSide == _RockerSide.left,
                accentColor: accentColor,
                leftHalf: true,
                enabled: widget.enabled,
                onPressed: () => _press(_RockerSide.left),
                onReleased: _release,
              ),
            ),
            Container(width: 1, color: accentColor.withValues(alpha: 0.45)),
            Expanded(
              child: _RockerHalf(
                icon: Icons.keyboard_arrow_right,
                isActive: _activeSide == _RockerSide.right,
                accentColor: accentColor,
                leftHalf: false,
                enabled: widget.enabled,
                onPressed: () => _press(_RockerSide.right),
                onReleased: _release,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RockerHalf extends StatelessWidget {
  const _RockerHalf({
    required this.icon,
    required this.isActive,
    required this.accentColor,
    required this.leftHalf,
    required this.enabled,
    required this.onPressed,
    required this.onReleased,
  });

  final IconData icon;
  final bool isActive;
  final Color accentColor;
  final bool leftHalf;
  final bool enabled;
  final VoidCallback onPressed;
  final VoidCallback onReleased;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.only(
      topLeft: leftHalf ? Radius.circular(58.r) : Radius.zero,
      bottomLeft: leftHalf ? Radius.circular(58.r) : Radius.zero,
      topRight: leftHalf ? Radius.zero : Radius.circular(58.r),
      bottomRight: leftHalf ? Radius.zero : Radius.circular(58.r),
    );

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => onPressed() : null,
        onTapUp: enabled ? (_) => onReleased() : null,
        onTapCancel: enabled ? onReleased : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            borderRadius: radius,
            color: isActive
                ? accentColor.withValues(alpha: 0.28)
                : Colors.transparent,
          ),
          child: Center(
            child: Icon(
              icon,
              size: 72.sp,
              color: isActive ? accentColor : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
