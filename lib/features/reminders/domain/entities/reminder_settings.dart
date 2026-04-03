class ReminderSettings {
  final int intervalMinutes;
  final String wakeUpTime;
  final String bedTime;
  final bool isEnabled;

  const ReminderSettings({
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
