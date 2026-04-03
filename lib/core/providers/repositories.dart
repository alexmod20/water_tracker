import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_tracker/features/goal/data/repositories/hive_goal_repository.dart';
import 'package:water_tracker/features/goal/domain/repositories/goal_repository.dart';
import 'package:water_tracker/features/home/data/repositories/hive_water_repository.dart';
import 'package:water_tracker/features/home/domain/repositories/water_repository.dart';
import 'package:water_tracker/features/reminders/data/repositories/hive_reminder_repository.dart';
import 'package:water_tracker/features/reminders/domain/repositories/reminder_repository.dart';
import 'package:water_tracker/features/settings/data/repositories/hive_presets_repository.dart';
import 'package:water_tracker/features/settings/data/repositories/hive_theme_repository.dart';
import 'package:water_tracker/features/settings/data/repositories/hive_user_settings_repository.dart';
import 'package:water_tracker/features/settings/domain/repositories/presets_repository.dart';
import 'package:water_tracker/features/settings/domain/repositories/theme_repository.dart';
import 'package:water_tracker/features/settings/domain/repositories/user_settings_repository.dart';

final waterRepositoryProvider = Provider<WaterRepository>(
  (ref) => HiveWaterRepository(),
);

final goalRepositoryProvider = Provider<GoalRepository>(
  (ref) => HiveGoalRepository(),
);

final reminderRepositoryProvider = Provider<ReminderRepository>(
  (ref) => HiveReminderRepository(),
);

final userSettingsRepositoryProvider = Provider<UserSettingsRepository>(
  (ref) => HiveUserSettingsRepository(),
);

final presetsRepositoryProvider = Provider<PresetsRepository>(
  (ref) => HivePresetsRepository(),
);

final themeRepositoryProvider = Provider<ThemeRepository>(
  (ref) => HiveThemeRepository(),
);
