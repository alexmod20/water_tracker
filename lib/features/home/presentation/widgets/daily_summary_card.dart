import 'package:flutter/material.dart';
import 'package:water_tracker/core/theme/app_theme.dart';
import 'package:water_tracker/core/utils/date_utils.dart';
import 'package:water_tracker/features/home/domain/entities/water_entry.dart';

class DailySummaryCard extends StatelessWidget {
  final List<WaterEntry> entries;

  const DailySummaryCard({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              children: [
                const Text('💧', style: TextStyle(fontSize: 32)),
                const SizedBox(height: 8),
                Text(
                  'No water logged yet today',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.slateText),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap a quick-add option above to start!',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    color: AppColors.slateText,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Today's Logs",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ...entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.softMistBlue,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          entry.icon,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.label,
                            style: Theme.of(
                              context,
                            ).textTheme.labelLarge?.copyWith(fontSize: 14),
                          ),
                          Text(
                            AppDateUtils.formatTime(entry.timestamp),
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${entry.amountMl} ml',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.oceanSkyBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
