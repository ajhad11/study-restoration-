import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color text;
    String label = status.replaceAll('_', ' ').toUpperCase();

    switch (status.toLowerCase()) {
      case 'in_progress':
        bg = AppColors.lightBlue;
        text = AppColors.primaryBlue;
        label = 'IN PROGRESS';
        break;
      case 'completed':
      case 'verified':
      case 'paid':
        bg = AppColors.lightGreen;
        text = AppColors.growthGreen;
        break;
      case 'flagged':
      case 'archived':
      case 'on_hold':
        bg = AppColors.lightRed;
        text = AppColors.dangerRed;
        break;
      case 'planning':
      case 'submitted':
      case 'pending':
        bg = AppColors.lightOrange;
        text = AppColors.warningOrange;
        break;
      default:
        bg = const Color(0xFFF3F4F6);
        text = AppColors.secondaryText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: text,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}


