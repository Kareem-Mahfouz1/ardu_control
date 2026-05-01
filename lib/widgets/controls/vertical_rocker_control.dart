import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme.dart';

/// Option 2 variant: modern vertical rocker control (up/down zones).
class VerticalRockerControl extends StatefulWidget {
  const VerticalRockerControl({
    super.key,
    required this.enabled,
    required this.onTopPressed,
    required this.onBottomPressed,
    required this.onReleased,
    this.width = 0,
    this.height = 0,
  });

  final bool enabled;
  final VoidCallback onTopPressed;
  final VoidCallback onBottomPressed;
  final VoidCallback onReleased;
  final double width;
  final double height;

  @override
  State<VerticalRockerControl> createState() => _VerticalRockerControlState();
}

enum _VerticalRockerSide { none, top, bottom }

class _VerticalRockerControlState extends State<VerticalRockerControl> {
  _VerticalRockerSide _activeSide = _VerticalRockerSide.none;

  void _press(_VerticalRockerSide side) {
    if (!widget.enabled) return;
    setState(() => _activeSide = side);
    if (side == _VerticalRockerSide.top) {
      widget.onTopPressed();
    } else {
      widget.onBottomPressed();
    }
  }

  void _release() {
    if (!widget.enabled) return;
    setState(() => _activeSide = _VerticalRockerSide.none);
    widget.onReleased();
  }

  @override
  Widget build(BuildContext context) {
    final Color accentColor = Theme.of(context).colorScheme.primary;
    return Opacity(
      opacity: widget.enabled ? 1 : 0.3,
      child: Container(
        width: widget.width == 0 ? 124.w : widget.width,
        height: widget.height == 0 ? 300.h : widget.height,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(64.r),
          border: Border.all(color: accentColor, width: 2.w),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: accentColor.withValues(alpha: 0.2),
              blurRadius: 14,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          children: <Widget>[
            Expanded(
              child: _RockerHalf(
                icon: Icons.keyboard_arrow_up,
                isActive: _activeSide == _VerticalRockerSide.top,
                accentColor: accentColor,
                topHalf: true,
                enabled: widget.enabled,
                onPressed: () => _press(_VerticalRockerSide.top),
                onReleased: _release,
              ),
            ),
            Container(height: 1, color: accentColor.withValues(alpha: 0.45)),
            Expanded(
              child: _RockerHalf(
                icon: Icons.keyboard_arrow_down,
                isActive: _activeSide == _VerticalRockerSide.bottom,
                accentColor: accentColor,
                topHalf: false,
                enabled: widget.enabled,
                onPressed: () => _press(_VerticalRockerSide.bottom),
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
    required this.topHalf,
    required this.enabled,
    required this.onPressed,
    required this.onReleased,
  });

  final IconData icon;
  final bool isActive;
  final Color accentColor;
  final bool topHalf;
  final bool enabled;
  final VoidCallback onPressed;
  final VoidCallback onReleased;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.only(
      topLeft: topHalf ? Radius.circular(62.r) : Radius.zero,
      topRight: topHalf ? Radius.circular(62.r) : Radius.zero,
      bottomLeft: topHalf ? Radius.zero : Radius.circular(62.r),
      bottomRight: topHalf ? Radius.zero : Radius.circular(62.r),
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
