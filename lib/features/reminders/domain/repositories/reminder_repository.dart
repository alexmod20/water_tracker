import 'package:water_tracker/features/reminders/domain/entities/reminder_settings.dart';

abstract interface class ReminderRepository {
  ReminderSettings? getReminderSettings();
  Future<void> saveReminderSettings(ReminderSettings settings);
}
