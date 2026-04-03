abstract interface class ThemeRepository {
  String getThemeMode();
  Future<void> setThemeMode(String mode);
}
