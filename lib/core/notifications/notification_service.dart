import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:water_tracker/features/reminders/domain/entities/reminder_settings.dart';

// Top-level function required by flutter_local_notifications for background isolate.
// Navigation is handled by _handleLaunchDetails() on cold start instead.
@pragma('vm:entry-point')
void _notificationBackgroundHandler(NotificationResponse response) {}

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static VoidCallback? _onNotificationTap;

  static Future<void> initialize({VoidCallback? onNotificationTap}) async {
    _onNotificationTap = onNotificationTap;

    tz.initializeTimeZones();
    final String timezoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneName));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOS = DarwinInitializationSettings();
    await _plugin.initialize(
      settings: const InitializationSettings(android: android, iOS: iOS),
      onDidReceiveNotificationResponse: _handleResponse,
      onDidReceiveBackgroundNotificationResponse: _notificationBackgroundHandler,
    );
    await _handleLaunchDetails();
  }

  static void _handleResponse(NotificationResponse response) {
    _onNotificationTap?.call();
  }

  static Future<void> _handleLaunchDetails() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details != null &&
        details.didNotificationLaunchApp &&
        details.notificationResponse != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onNotificationTap?.call();
      });
    }
  }

  static Future<void> requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  static Future<void> cancelAll() => _plugin.cancelAll();

  static Future<void> scheduleReminders(ReminderSettings settings) async {
    await cancelAll();
    if (!settings.isEnabled) return;

    final slots = _buildTimeSlots(settings);

    for (var i = 0; i < slots.length; i++) {
      final slot = slots[i];
      final scheduledTime = _nextInstanceOfTime(slot.hour, slot.minute);
      await _plugin.zonedSchedule(
        id: 100 + i,
        title: 'Time to hydrate! 💧',
        body: 'Keep your streak going — log some water now.',
        scheduledDate: scheduledTime,
        notificationDetails: _notificationDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  // Build a list of time slots from wakeUpTime to bedTime at intervalMinutes spacing.
  static List<TimeOfDay> _buildTimeSlots(ReminderSettings settings) {
    final wakeMinutes = _parseMinutes(settings.wakeUpTime);
    final bedMinutes = _parseMinutes(settings.bedTime);
    final interval = settings.intervalMinutes;

    if (interval <= 0) return [];

    final slots = <TimeOfDay>[];
    int current = wakeMinutes;
    while (current < bedMinutes) {
      slots.add(TimeOfDay(hour: current ~/ 60, minute: current % 60));
      current += interval;
    }
    return slots;
  }

  static int _parseMinutes(String hhmm) {
    final parts = hhmm.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  static NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'hydration_reminders',
        'Hydration Reminders',
        channelDescription: 'Periodic reminders to drink water',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );
  }
}
