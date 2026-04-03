import 'package:water_tracker/features/reminders/data/models/reminder_settings_model.dart';
import 'package:water_tracker/features/reminders/domain/entities/reminder_settings.dart';

class ReminderSettingsMapper {
  static ReminderSettings toEntity(ReminderSettingsModel model) =>
      ReminderSettings(
        intervalMinutes: model.intervalMinutes,
        wakeUpTime: model.wakeUpTime,
        bedTime: model.bedTime,
        isEnabled: model.isEnabled,
      );

  static ReminderSettingsModel toModel(ReminderSettings entity) =>
      ReminderSettingsModel(
        intervalMinutes: entity.intervalMinutes,
        wakeUpTime: entity.wakeUpTime,
        bedTime: entity.bedTime,
        isEnabled: entity.isEnabled,
      );
}
