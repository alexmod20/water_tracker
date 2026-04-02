import 'package:flutter/material.dart';
import 'package:water_tracker/core/theme/app_theme.dart';

class StreakBadge extends StatelessWidget {
  final int streak;

  const StreakBadge({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: streak > 0
            ? AppColors.freshMintGreen.withValues(alpha: 0.12)
            : AppColors.softMistBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(streak > 0 ? '🔥' : '💧', style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$streak day${streak != 1 ? 's' : ''}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: streak > 0
                      ? AppColors.freshMintGreen
                      : AppColors.charcoalInk,
                ),
              ),
              Text(
                'Streak',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12,
                  color: AppColors.slateText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
