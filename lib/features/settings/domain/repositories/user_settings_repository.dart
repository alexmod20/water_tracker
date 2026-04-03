abstract interface class UserSettingsRepository {
  String getUserName();
  Future<void> setUserName(String name);
  bool hasCompletedOnboarding();
  Future<void> setOnboardingComplete();
}
