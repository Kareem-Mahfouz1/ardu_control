import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme.dart';

/// Rectangular two-state latch selector.
class LatchButton extends StatelessWidget {
  const LatchButton({super.key, required this.isOpen, required this.onChanged});

  final bool isOpen;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final Color accentColor = Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: 250.w,
      height: 42.h,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: accentColor, width: 2.w),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _LatchSegment(
                selected: isOpen,
                label: 'OPEN',
                icon: Icons.lock_open,
                accentColor: accentColor,
                onTap: () => onChanged(true),
                leftSegment: true,
              ),
            ),
            Expanded(
              child: _LatchSegment(
                selected: !isOpen,
                label: 'CLOSE',
                icon: Icons.lock,
                accentColor: accentColor,
                onTap: () => onChanged(false),
                leftSegment: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LatchSegment extends StatelessWidget {
  const _LatchSegment({
    required this.selected,
    required this.label,
    required this.icon,
    required this.accentColor,
    required this.onTap,
    required this.leftSegment,
  });

  final bool selected;
  final String label;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;
  final bool leftSegment;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.only(
      topLeft: leftSegment ? Radius.circular(9.r) : Radius.zero,
      bottomLeft: leftSegment ? Radius.circular(9.r) : Radius.zero,
      topRight: leftSegment ? Radius.zero : Radius.circular(9.r),
      bottomRight: leftSegment ? Radius.zero : Radius.circular(9.r),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? accentColor : Colors.transparent,
            borderRadius: radius,
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  icon,
                  size: 24.sp,
                  color: selected
                      ? AppColors.textOnAccent
                      : AppColors.textSecondary,
                ),
                SizedBox(width: 6.w),
                Text(
                  label,
                  style: TextStyle(
                    color: selected
                        ? AppColors.textOnAccent
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
