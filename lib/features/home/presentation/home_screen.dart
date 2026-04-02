import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:water_tracker/core/database/hive_service.dart';
import 'package:water_tracker/core/theme/app_theme.dart';
import 'package:water_tracker/core/utils/date_utils.dart';
import 'package:water_tracker/features/home/presentation/home_controller.dart';
import 'package:water_tracker/features/home/presentation/widgets/water_progress_ring.dart';
import 'package:water_tracker/features/home/presentation/widgets/quick_add_section.dart';
import 'package:water_tracker/features/home/presentation/widgets/stats_row.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeControllerProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: () {
              final cs = Theme.of(context).colorScheme;
              final isDark = cs.brightness == Brightness.dark;
              return [
                cs.surface,
                isDark
                    ? AppColors.darkSurface.withValues(alpha: 0.5)
                    : AppColors.softMistBlue.withValues(alpha: 0.5),
                isDark ? AppColors.darkSurface : AppColors.softMistBlue,
              ];
            }(),
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppDateUtils.greetingMessage(),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.slateText,
                                  fontSize: 14,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            HiveService.getUserName(),
                            style: Theme.of(context).textTheme.headlineLarge
                                ?.copyWith(
                                  fontSize: 24,
                                  color: AppColors.charcoalInk,
                                ),
                          ),
                        ],
                      ),
                      // Settings Button
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.pureWhite,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: AppColors.oceanSkyBlue,
                          ),
                          tooltip: 'Settings',
                          onPressed: () => context.push('/settings'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Progress Ring
                Center(
                  child: WaterProgressRing(
                    currentMl: state.totalMl,
                    goalMl: state.goalMl,
                  ),
                ),

                const SizedBox(height: 32),

                // Stats Row: Streak & Recent History
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: StatsRow(
                    streak: state.streak,
                    entries: state.todayEntries,
                  ),
                ),

                const SizedBox(height: 32),

                // Quick Add Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: QuickAddSection(
                    onAdd: (amount, label, icon) {
                      ref
                          .read(homeControllerProvider.notifier)
                          .addWater(amount, label, icon);
                    },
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
