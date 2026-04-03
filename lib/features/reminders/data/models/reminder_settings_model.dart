import 'package:hive/hive.dart';

part 'reminder_settings_model.g.dart';

@HiveType(typeId: 1)
class ReminderSettingsModel extends HiveObject {
  @HiveField(0)
  int intervalMinutes;

  @HiveField(1)
  String wakeUpTime;

  @HiveField(2)
  String bedTime;

  @HiveField(3)
  bool isEnabled;

  ReminderSettingsModel({
    required this.intervalMinutes,
    required this.wakeUpTime,
    required this.bedTime,
    required this.isEnabled,
  });
}
