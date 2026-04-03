import 'package:water_tracker/features/home/domain/entities/water_entry.dart';

abstract interface class WaterRepository {
  List<WaterEntry> getTodayEntries();
  List<WaterEntry> getEntriesForDate(DateTime date);
  Future<void> addWaterEntry(WaterEntry entry);
  Future<void> deleteEntry(WaterEntry entry);
  Map<String, int> getDailyTotalsCache();
  Future<void> updateDailyTotal(String dateKey, int totalMl);
  bool isCacheSeeded();
  Future<void> seedDailyTotalsCache();
  int getStreak();
  String? getLastActiveDate();
  Future<void> updateStreak(int count, String date);
}
