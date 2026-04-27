import 'package:flutter/material.dart';
import '../models/bus_model.dart';
import '../utils/theme.dart';

class StatusBadge extends StatelessWidget {
  final BusStatus status;
  final bool showDot;

  const StatusBadge({super.key, required this.status, this.showDot = true});

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (status) {
      BusStatus.onRoute => (AppTheme.primary, 'On Route'),
      BusStatus.atStop => (AppTheme.success, 'At Stop'),
      BusStatus.delayed => (AppTheme.warning, 'Delayed'),
      BusStatus.offline => (Colors.grey, 'Offline'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
