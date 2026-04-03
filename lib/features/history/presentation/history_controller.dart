import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_tracker/core/providers/repositories.dart';
import 'package:water_tracker/features/home/domain/entities/water_entry.dart';
import 'package:water_tracker/features/home/domain/repositories/water_repository.dart';
import 'package:water_tracker/features/goal/domain/repositories/goal_repository.dart';

class HistoryState {
  final int goal;

  const HistoryState({required this.goal});
}

class HistoryController extends Notifier<HistoryState> {
  late WaterRepository _waterRepo;
  late GoalRepository _goalRepo;

  @override
  HistoryState build() {
    _waterRepo = ref.read(waterRepositoryProvider);
    _goalRepo = ref.read(goalRepositoryProvider);
    return HistoryState(goal: _goalRepo.getGoal());
  }

  List<WaterEntry> getEntriesForDate(DateTime date) =>
      _waterRepo.getEntriesForDate(date);
}

final historyControllerProvider =
    NotifierProvider<HistoryController, HistoryState>(HistoryController.new);
