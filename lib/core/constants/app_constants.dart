class AppConstants {
  static const int defaultGoalMl = 2500;
  static const int minGoalMl = 500;
  static const int maxGoalMl = 5000;
  static const int goalStepMl = 50;

  static const List<int> presetAmounts = [150, 250, 330, 500];
  static const List<String> presetLabels = [
    'Small Glass',
    'Glass',
    'Can',
    'Bottle',
  ];
  static const List<String> presetIcons = ['🥃', '🥛', '🥤', '🍶'];

  static const List<int> presetFrequenciesMinutes = [30, 60, 90, 120];
  static const List<String> presetFrequencyLabels = [
    'Every 30 min',
    'Every 1 hour',
    'Every 1.5 hours',
    'Every 2 hours',
  ];

  // Hive box names
  static const String waterEntriesBox = 'water_entries';
  static const String settingsBox = 'settings';

  // Hive keys
  static const String goalKey = 'daily_goal';
  static const String reminderKey = 'reminder_settings';
  static const String streakCountKey = 'streak_count';
  static const String lastActiveDateKey = 'last_active_date';
  static const String userNameKey = 'user_name';
  static const String dailyTotalsCacheKey = 'daily_totals_cache';
  static const String cacheSeededKey = 'cache_seeded';
  static const String customPresetsKey = 'custom_presets';
  static const List<int> defaultCustomPresets = [250, 500, 750];
  static const String hasCompletedOnboardingKey = 'has_completed_onboarding';
  static const String themeModeKey = 'theme_mode';
}
