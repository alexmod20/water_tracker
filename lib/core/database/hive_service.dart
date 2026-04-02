import 'package:hive_flutter/hive_flutter.dart';
import 'package:water_tracker/core/constants/app_constants.dart';
import 'package:water_tracker/core/utils/date_utils.dart';
import 'package:water_tracker/features/home/domain/water_entry.dart';
import 'package:water_tracker/features/reminders/domain/reminder_settings.dart';

class HiveService {
  static late Box<WaterEntry> waterEntriesBox;
  static late Box<dynamic> settingsBox;

  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(WaterEntryAdapter());
    Hive.registerAdapter(ReminderSettingsAdapter());

    waterEntriesBox = await Hive.openBox<WaterEntry>(
      AppConstants.waterEntriesBox,
    );
    settingsBox = await Hive.openBox<dynamic>(AppConstants.settingsBox);
  }

  // Water Entries
  static Future<void> addWaterEntry(WaterEntry entry) async {
    await waterEntriesBox.add(entry);
  }

  static List<WaterEntry> getTodayEntries() {
    final now = DateTime.now();
    return waterEntriesBox.values.where((entry) {
      return entry.timestamp.year == now.year &&
          entry.timestamp.month == now.month &&
          entry.timestamp.day == now.day;
    }).toList()..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  static List<WaterEntry> getEntriesForDate(DateTime date) {
    return waterEntriesBox.values.where((entry) {
      return entry.timestamp.year == date.year &&
          entry.timestamp.month == date.month &&
          entry.timestamp.day == date.day;
    }).toList();
  }

  static List<WaterEntry> getAllEntries() {
    return waterEntriesBox.values.toList();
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
  static ReminderSettings? getReminderSettings() {
    return settingsBox.get(AppConstants.reminderKey) as ReminderSettings?;
  }

  static Future<void> saveReminderSettings(ReminderSettings settings) async {
    await settingsBox.put(AppConstants.reminderKey, settings);
  }

  // Water Entry Deletion
  static Future<void> deleteEntry(WaterEntry entry) async {
    await entry.delete();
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

  static Future<void> seedDailyTotalsCache() async {
    final all = getAllEntries();
    final Map<String, int> cache = {};
    for (final e in all) {
      final key = AppDateUtils.dateKey(e.timestamp);
      cache[key] = (cache[key] ?? 0) + e.amountMl;
    }
    await settingsBox.put(AppConstants.dailyTotalsCacheKey, cache);
    await settingsBox.put(AppConstants.cacheSeededKey, true);
  }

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
      settingsBox.get(AppConstants.themeModeKey, defaultValue: 'system') as String;

  static Future<void> setThemeMode(String mode) =>
      settingsBox.put(AppConstants.themeModeKey, mode);
}
