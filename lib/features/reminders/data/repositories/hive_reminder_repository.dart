import 'package:water_tracker/core/database/hive_service.dart';
import 'package:water_tracker/core/notifications/notification_service.dart';
import 'package:water_tracker/features/reminders/data/mappers/reminder_settings_mapper.dart';
import 'package:water_tracker/features/reminders/domain/entities/reminder_settings.dart';
import 'package:water_tracker/features/reminders/domain/repositories/reminder_repository.dart';

class HiveReminderRepository implements ReminderRepository {
  @override
  ReminderSettings? getReminderSettings() {
    final model = HiveService.getReminderSettingsModel();
    if (model == null) return null;
    return ReminderSettingsMapper.toEntity(model);
  }

  @override
  Future<void> saveReminderSettings(ReminderSettings settings) async {
    await HiveService.saveReminderSettingsModel(
      ReminderSettingsMapper.toModel(settings),
    );
    if (settings.isEnabled) {
      await NotificationService.requestPermission();
      await NotificationService.scheduleReminders(settings);
    } else {
      await NotificationService.cancelAll();
    }
  }
}
