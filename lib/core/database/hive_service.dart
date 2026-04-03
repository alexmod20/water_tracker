import 'package:hive_flutter/hive_flutter.dart';
import 'package:water_tracker/core/constants/app_constants.dart';
import 'package:water_tracker/features/home/data/models/water_entry_model.dart';
import 'package:water_tracker/features/reminders/data/models/reminder_settings_model.dart';

class HiveService {
  static late Box<WaterEntryModel> waterEntriesBox;
  static late Box<dynamic> settingsBox;

  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(WaterEntryModelAdapter());
    Hive.registerAdapter(ReminderSettingsModelAdapter());

    waterEntriesBox = await Hive.openBox<WaterEntryModel>(
      AppConstants.waterEntriesBox,
    );
    settingsBox = await Hive.openBox<dynamic>(AppConstants.settingsBox);
  }

  // Goal
  static int getGoal() {
    return settingsBox.get(
          AppConstants.goalKey,
          defaultValue: AppConstants.defaultGoalMl,
        )
        as int;
  }

  static Future<void> setGoal(int goalMl) async {
    await settingsBox.put(AppConstants.goalKey, goalMl);
  }

  // Streak
  static int getStreak() {
    return settingsBox.get(AppConstants.streakCountKey, defaultValue: 0) as int;
  }

  static String? getLastActiveDate() {
    return settingsBox.get(AppConstants.lastActiveDateKey) as String?;
  }

  static Future<void> updateStreak(int count, String date) async {
    await settingsBox.put(AppConstants.streakCountKey, count);
    await settingsBox.put(AppConstants.lastActiveDateKey, date);
  }

  // Reminders
  static ReminderSettingsModel? getReminderSettingsModel() {
    return settingsBox.get(AppConstants.reminderKey) as ReminderSettingsModel?;
  }

  static Future<void> saveReminderSettingsModel(
    ReminderSettingsModel model,
  ) async {
    await settingsBox.put(AppConstants.reminderKey, model);
  }

  // Daily Totals Cache
  static Map<String, int> getDailyTotalsCache() {
    final raw = settingsBox.get(
      AppConstants.dailyTotalsCacheKey,
      defaultValue: <dynamic, dynamic>{},
    ) as Map;
    return Map<String, int>.fromEntries(
      raw.entries.map((e) => MapEntry(e.key.toString(), e.value as int)),
    );
  }

  static Future<void> updateDailyTotal(String dateKey, int totalMl) async {
    final cache = getDailyTotalsCache();
    cache[dateKey] = totalMl;
    await settingsBox.put(AppConstants.dailyTotalsCacheKey, cache);
  }

  static bool isCacheSeeded() =>
      settingsBox.get(AppConstants.cacheSeededKey, defaultValue: false) as bool;

  // Custom Presets
  static List<int> getCustomPresets() {
    final raw = settingsBox.get(
      AppConstants.customPresetsKey,
      defaultValue: AppConstants.defaultCustomPresets,
    ) as List;
    return raw.cast<int>();
  }

  static Future<void> saveCustomPresets(List<int> presets) =>
      settingsBox.put(AppConstants.customPresetsKey, presets);

  // Onboarding
  static bool hasCompletedOnboarding() =>
      settingsBox.get(
        AppConstants.hasCompletedOnboardingKey,
        defaultValue: false,
      ) as bool;

  static Future<void> setOnboardingComplete() =>
      settingsBox.put(AppConstants.hasCompletedOnboardingKey, true);

  // User Name
  static String getUserName() {
    return settingsBox.get(
          AppConstants.userNameKey,
          defaultValue: 'You',
        )
        as String;
  }

  static Future<void> setUserName(String name) async {
    await settingsBox.put(AppConstants.userNameKey, name);
  }

  // Theme Mode
  static String getThemeMode() =>
      settingsBox.get(AppConstants.themeModeKey, defaultValue: 'system')
          as String;

  static Future<void> setThemeMode(String mode) =>
      settingsBox.put(AppConstants.themeModeKey, mode);
}
