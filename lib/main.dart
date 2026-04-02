import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_tracker/core/database/hive_service.dart';
import 'package:water_tracker/core/notifications/notification_service.dart';
import 'package:water_tracker/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  if (!HiveService.isCacheSeeded()) await HiveService.seedDailyTotalsCache();
  await NotificationService.initialize();
  runApp(const ProviderScope(child: WaterTrackerApp()));
}
