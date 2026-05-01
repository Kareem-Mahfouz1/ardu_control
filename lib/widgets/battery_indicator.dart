import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/bluetooth_service.dart';

/// Compact battery status indicator for the top bar.
///
/// Displays voltage and percent with a color-coded icon:
/// - Green (> 50%)
/// - Orange (20-50%, the app accent)
/// - Red (< 20%)
/// - Gray with battery_unknown when null (no data received)
class BatteryIndicator extends StatelessWidget {
  const BatteryIndicator({required this.status, super.key});

  final BatteryStatus? status;

  Color _getColorForPercent(int percent, Color accentColor) {
    if (percent > 50) {
      return const Color(0xFF4CAF50); // Green
    } else if (percent >= 20) {
      return accentColor; // Accent from theme
    } else {
      return const Color(0xFFE53935); // Red
    }
  }

  IconData _getIconForPercent(int percent) {
    if (percent > 75) {
      return Icons.battery_full;
    } else if (percent > 50) {
      return Icons.battery_5_bar;
    } else if (percent > 25) {
      return Icons.battery_3_bar;
    } else {
      return Icons.battery_1_bar;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color accentColor = Theme.of(context).colorScheme.primary;

    if (status == null) {
      return Row(
        children: <Widget>[
          const Icon(
            Icons.battery_unknown,
            size: 18,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 4),
          const Text(
            'No data',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      );
    }

    final Color statusColor = _getColorForPercent(status!.percent, accentColor);
    final IconData icon = _getIconForPercent(status!.percent);

    return Row(
      children: <Widget>[
        Icon(icon, size: 18, color: statusColor),
        const SizedBox(width: 4),
        Text(
          '${status!.voltage.toStringAsFixed(1)}V · ${status!.percent}%',
          style: TextStyle(
            color: statusColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
