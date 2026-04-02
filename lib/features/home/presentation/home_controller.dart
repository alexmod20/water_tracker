import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_tracker/core/database/hive_service.dart';
import 'package:water_tracker/core/utils/date_utils.dart';
import 'package:water_tracker/features/home/domain/water_entry.dart';

class HomeState {
  final List<WaterEntry> todayEntries;
  final int totalMl;
  final int goalMl;
  final int streak;
  final bool isGoalReached;

  HomeState({
    required this.todayEntries,
    required this.totalMl,
    required this.goalMl,
    required this.streak,
    required this.isGoalReached,
  });

  HomeState copyWith({
    List<WaterEntry>? todayEntries,
    int? totalMl,
    int? goalMl,
    int? streak,
    bool? isGoalReached,
  }) {
    return HomeState(
      todayEntries: todayEntries ?? this.todayEntries,
      totalMl: totalMl ?? this.totalMl,
      goalMl: goalMl ?? this.goalMl,
      streak: streak ?? this.streak,
      isGoalReached: isGoalReached ?? this.isGoalReached,
    );
  }
}

class HomeController extends Notifier<HomeState> {
  @override
  HomeState build() {
    return _loadState();
  }

  HomeState _loadState() {
    final entries = HiveService.getTodayEntries();
    final total = entries.fold<int>(0, (sum, e) => sum + e.amountMl);
    final goal = HiveService.getGoal();
    final streak = _calculateStreak();

    return HomeState(
      todayEntries: entries,
      totalMl: total,
      goalMl: goal,
      streak: streak,
      isGoalReached: total >= goal,
    );
  }

  void addWater(int amountMl, String label, String icon) {
    final entry = WaterEntry(
      amountMl: amountMl,
      timestamp: DateTime.now(),
      label: label,
      icon: icon,
    );
    HiveService.addWaterEntry(entry);

    // Update daily totals cache for today
    final todayKey = AppDateUtils.todayKey();
    final cache = HiveService.getDailyTotalsCache();
    HiveService.updateDailyTotal(todayKey, (cache[todayKey] ?? 0) + amountMl);

    // Update streak
    _updateStreak();

    // Refresh state
    state = _loadState();
  }

  Future<void> deleteEntry(WaterEntry entry) async {
    final dateKey = AppDateUtils.dateKey(entry.timestamp);
    await HiveService.deleteEntry(entry);

    // Recalculate total for that date and update cache
    final remaining = HiveService.getEntriesForDate(entry.timestamp);
    final newTotal = remaining.fold<int>(0, (s, e) => s + e.amountMl);
    await HiveService.updateDailyTotal(dateKey, newTotal);

    state = _loadState();
  }

  void refresh() {
    state = _loadState();
  }

  int _calculateStreak() {
    final goal = HiveService.getGoal();
    final cache = HiveService.getDailyTotalsCache();
    int streak = 0;

    for (int i = 0; i <= 365; i++) {
      final key = AppDateUtils.dateKey(
        DateTime.now().subtract(Duration(days: i)),
      );
      if ((cache[key] ?? 0) >= goal) {
        streak++;
      } else {
        break;
      }
    }

    HiveService.updateStreak(streak, AppDateUtils.todayKey());
    return streak;
  }

  void _updateStreak() {
    final lastDate = HiveService.getLastActiveDate();
    final today = AppDateUtils.todayKey();

    if (lastDate != today) {
      HiveService.updateStreak(_calculateStreak(), today);
    }
  }
}

final homeControllerProvider = NotifierProvider<HomeController, HomeState>(
  HomeController.new,
);
