import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_tracker/core/providers/repositories.dart';
import 'package:water_tracker/core/utils/date_utils.dart';
import 'package:water_tracker/features/home/domain/entities/water_entry.dart';
import 'package:water_tracker/features/home/domain/repositories/water_repository.dart';
import 'package:water_tracker/features/goal/domain/repositories/goal_repository.dart';
import 'package:water_tracker/features/settings/domain/repositories/user_settings_repository.dart';

class HomeState {
  final List<WaterEntry> todayEntries;
  final int totalMl;
  final int goalMl;
  final int streak;
  final bool isGoalReached;
  final String userName;

  HomeState({
    required this.todayEntries,
    required this.totalMl,
    required this.goalMl,
    required this.streak,
    required this.isGoalReached,
    required this.userName,
  });

  HomeState copyWith({
    List<WaterEntry>? todayEntries,
    int? totalMl,
    int? goalMl,
    int? streak,
    bool? isGoalReached,
    String? userName,
  }) {
    return HomeState(
      todayEntries: todayEntries ?? this.todayEntries,
      totalMl: totalMl ?? this.totalMl,
      goalMl: goalMl ?? this.goalMl,
      streak: streak ?? this.streak,
      isGoalReached: isGoalReached ?? this.isGoalReached,
      userName: userName ?? this.userName,
    );
  }
}

class HomeController extends Notifier<HomeState> {
  late WaterRepository _waterRepo;
  late GoalRepository _goalRepo;
  late UserSettingsRepository _userRepo;

  @override
  HomeState build() {
    _waterRepo = ref.read(waterRepositoryProvider);
    _goalRepo = ref.read(goalRepositoryProvider);
    _userRepo = ref.read(userSettingsRepositoryProvider);
    _refreshStreakIfNewDay();
    return _loadState();
  }

  HomeState _loadState() {
    final entries = _waterRepo.getTodayEntries();
    final total = entries.fold<int>(0, (sum, e) => sum + e.amountMl);
    final goal = _goalRepo.getGoal();
    final streak = _waterRepo.getStreak();
    final userName = _userRepo.getUserName();

    return HomeState(
      todayEntries: entries,
      totalMl: total,
      goalMl: goal,
      streak: streak,
      isGoalReached: total >= goal,
      userName: userName,
    );
  }

  void addWater(int amountMl, String label, String icon) {
    final entry = WaterEntry(
      amountMl: amountMl,
      timestamp: DateTime.now(),
      label: label,
      icon: icon,
    );
    _waterRepo.addWaterEntry(entry);

    final todayKey = AppDateUtils.todayKey();
    final cache = _waterRepo.getDailyTotalsCache();
    final previousTotal = cache[todayKey] ?? 0;
    final newTotal = previousTotal + amountMl;
    _waterRepo.updateDailyTotal(todayKey, newTotal);

    // Recalculate streak only when crossing the goal threshold for the first time today.
    final goal = _goalRepo.getGoal();
    if (previousTotal < goal && newTotal >= goal) {
      _waterRepo.updateStreak(_calculateStreak(), todayKey);
    }

    state = _loadState();
  }

  Future<void> deleteEntry(WaterEntry entry) async {
    final dateKey = AppDateUtils.dateKey(entry.timestamp);
    final todayKey = AppDateUtils.todayKey();
    final goal = _goalRepo.getGoal();
    final cache = _waterRepo.getDailyTotalsCache();
    final previousTotal = cache[todayKey] ?? 0;

    await _waterRepo.deleteEntry(entry);

    final remaining = _waterRepo.getEntriesForDate(entry.timestamp);
    final newTotal = remaining.fold<int>(0, (s, e) => s + e.amountMl);
    await _waterRepo.updateDailyTotal(dateKey, newTotal);

    // If today's total drops below goal, streak may have broken — recalculate.
    if (dateKey == todayKey && previousTotal >= goal && newTotal < goal) {
      await _waterRepo.updateStreak(_calculateStreak(), todayKey);
    }

    state = _loadState();
  }

  void refresh() {
    _refreshStreakIfNewDay();
    state = _loadState();
  }

  void _refreshStreakIfNewDay() {
    final today = AppDateUtils.todayKey();
    if (_waterRepo.getLastActiveDate() != today) {
      _waterRepo.updateStreak(_calculateStreak(), today);
    }
  }

  int _calculateStreak() {
    final goal = _goalRepo.getGoal();
    final cache = _waterRepo.getDailyTotalsCache();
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

    return streak;
  }
}

final homeControllerProvider = NotifierProvider<HomeController, HomeState>(
  HomeController.new,
);
