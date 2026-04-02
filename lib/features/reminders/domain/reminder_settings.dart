import 'package:hive/hive.dart';

part 'reminder_settings.g.dart';

@HiveType(typeId: 1)
class ReminderSettings extends HiveObject {
  @HiveField(0)
  int intervalMinutes;

  @HiveField(1)
  String wakeUpTime;

  @HiveField(2)
  String bedTime;

  @HiveField(3)
  bool isEnabled;

  ReminderSettings({
    required this.intervalMinutes,
    required this.wakeUpTime,
    required this.bedTime,
    required this.isEnabled,
  });

  ReminderSettings copyWith({
    int? intervalMinutes,
    String? wakeUpTime,
    String? bedTime,
    bool? isEnabled,
  }) {
    return ReminderSettings(
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      wakeUpTime: wakeUpTime ?? this.wakeUpTime,
      bedTime: bedTime ?? this.bedTime,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }
}
