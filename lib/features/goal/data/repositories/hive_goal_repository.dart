import 'package:water_tracker/core/database/hive_service.dart';
import 'package:water_tracker/features/goal/domain/repositories/goal_repository.dart';

class HiveGoalRepository implements GoalRepository {
  @override
  int getGoal() => HiveService.getGoal();

  @override
  Future<void> setGoal(int goalMl) => HiveService.setGoal(goalMl);
}
