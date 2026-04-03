import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_tracker/core/theme/app_theme.dart';
import 'package:water_tracker/core/utils/date_utils.dart';
import 'package:water_tracker/features/home/domain/entities/water_entry.dart';
import 'package:water_tracker/features/home/presentation/home_controller.dart';
import 'package:water_tracker/features/history/presentation/history_controller.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.oceanSkyBlue,
          unselectedLabelColor: AppColors.slateText,
          indicatorColor: AppColors.oceanSkyBlue,
          tabs: const [
            Tab(text: 'Day'),
            Tab(text: 'Week'),
            Tab(text: 'Month'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [_DayView(), _WeekView(), _MonthView()],
      ),
    );
  }
}

// --- Day View ---
class _DayView extends ConsumerWidget {
  const _DayView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeControllerProvider);
    final entries = state.todayEntries;
    final total = state.totalMl;
    final goal = state.goalMl;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats row
          Row(
            children: [
              _StatCard(
                label: "Today's Total",
                value: '$total ml',
                color: AppColors.oceanSkyBlue,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'Goal',
                value: '$goal ml',
                color: AppColors.freshMintGreen,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Log entries
          Text("Today's Logs", style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'No entries yet today',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return Dismissible(
                  key: Key(entry.timestamp.toIso8601String()),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: AppColors.coralAlert,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.white,
                    ),
                  ),
                  onDismissed: (_) {
                    ref
                        .read(homeControllerProvider.notifier)
                        .deleteEntry(entry);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Entry deleted'),
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        action: SnackBarAction(
                          label: 'Undo',
                          onPressed: () {
                            ref
                                .read(homeControllerProvider.notifier)
                                .addWater(
                                  entry.amountMl,
                                  entry.label,
                                  entry.icon,
                                );
                          },
                        ),
                      ),
                    );
                  },
                  child: _LogTile(entry: entry),
                );
              },
            ),
        ],
      ),
    );
  }
}

// --- Week View ---
class _WeekView extends ConsumerWidget {
  const _WeekView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(historyControllerProvider).goal;
    final controller = ref.read(historyControllerProvider.notifier);
    final days = AppDateUtils.lastNDays(7);
    final dailyTotals = <double>[];
    final labels = <String>[];

    for (final day in days) {
      final entries = controller.getEntriesForDate(day);
      final total = entries.fold<int>(0, (s, e) => s + e.amountMl);
      dailyTotals.add(total.toDouble());
      labels.add(AppDateUtils.formatDayShort(day));
    }

    final weeklyAvg = dailyTotals.isEmpty
        ? 0
        : (dailyTotals.reduce((a, b) => a + b) / dailyTotals.length).round();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Weekly average
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.softMistBlue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.trending_up_rounded,
                      color: AppColors.oceanSkyBlue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weekly Average',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        '$weeklyAvg ml',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.oceanSkyBlue,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Chart
          Text('This Week', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY:
                    (goal * 1.2).toDouble() >
                        dailyTotals.fold(0.0, (a, b) => a > b ? a : b)
                    ? (goal * 1.2).toDouble()
                    : dailyTotals.fold(0.0, (a, b) => a > b ? a : b) * 1.2,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '${rod.toY.toInt()} ml',
                        const TextStyle(
                          color: AppColors.pureWhite,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx >= 0 && idx < labels.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              labels[idx],
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.slateText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  horizontalInterval: goal.toDouble(),
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppColors.silverDivider,
                    strokeWidth: 1,
                    dashArray: [5, 5],
                  ),
                  drawVerticalLine: false,
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(dailyTotals.length, (i) {
                  final reachedGoal = dailyTotals[i] >= goal;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: dailyTotals[i],
                        color: reachedGoal
                            ? AppColors.freshMintGreen
                            : AppColors.oceanSkyBlue,
                        width: 20,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(6),
                          topRight: Radius.circular(6),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Month View ---
class _MonthView extends ConsumerWidget {
  const _MonthView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(historyControllerProvider).goal;
    final controller = ref.read(historyControllerProvider.notifier);
    final days = AppDateUtils.lastNDays(30);

    // Aggregate into weeks (4 groups of ~7 days)
    final weekLabels = ['Week 4', 'Week 3', 'Week 2', 'Week 1'];
    final weekTotals = <double>[0, 0, 0, 0];
    final weekDaysCounted = <int>[0, 0, 0, 0];
    int goalDays = 0;

    for (int i = 0; i < days.length; i++) {
      final entries = controller.getEntriesForDate(days[i]);
      final total = entries.fold<int>(0, (s, e) => s + e.amountMl);
      if (total >= goal) goalDays++;
      final weekIndex = i ~/ 7;
      if (weekIndex < 4) {
        weekTotals[weekIndex] += total;
        weekDaysCounted[weekIndex]++;
      }
    }

    final weekAverages = List.generate(4, (i) {
      return weekDaysCounted[i] > 0 ? weekTotals[i] / weekDaysCounted[i] : 0.0;
    });

    final monthlyAvg = weekAverages.isEmpty
        ? 0
        : (weekAverages.reduce((a, b) => a + b) / weekAverages.length).round();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _StatCard(
                label: 'Avg / Day',
                value: '$monthlyAvg ml',
                color: AppColors.oceanSkyBlue,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'Goals Hit',
                value: '$goalDays / ${days.length}',
                color: AppColors.freshMintGreen,
              ),
            ],
          ),
          const SizedBox(height: 24),

          Text(
            'Weekly Averages',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY:
                    weekAverages.fold(0.0, (a, b) => a > b ? a : b) * 1.3 + 100,
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx >= 0 && idx < weekLabels.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              weekLabels[idx],
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.slateText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(4, (i) {
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: weekAverages[i],
                        color: AppColors.oceanSkyBlue,
                        width: 28,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(6),
                          topRight: Radius.circular(6),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Shared Widgets ---
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: AppColors.slateText),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogTile extends StatelessWidget {
  final WaterEntry entry;

  const _LogTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Padding(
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
              child: Text(entry.icon, style: const TextStyle(fontSize: 18)),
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
    );
  }
}
