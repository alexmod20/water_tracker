import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_tracker/core/database/hive_service.dart';
import 'package:water_tracker/core/notifications/notification_service.dart';
import 'package:water_tracker/core/router/app_router.dart';
import 'package:water_tracker/features/home/data/repositories/hive_water_repository.dart';
import 'package:water_tracker/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  final waterRepo = HiveWaterRepository();
  if (!waterRepo.isCacheSeeded()) await waterRepo.seedDailyTotalsCache();
  await NotificationService.initialize(
    onNotificationTap: () => appRouter.go('/'),
  );
  runApp(const ProviderScope(child: WaterTrackerApp()));
}
