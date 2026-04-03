abstract interface class GoalRepository {
  int getGoal();
  Future<void> setGoal(int goalMl);
}
