import 'package:water_tracker/core/constants/app_constants.dart';
import 'package:water_tracker/core/database/hive_service.dart';
import 'package:water_tracker/core/utils/date_utils.dart';
import 'package:water_tracker/features/home/data/mappers/water_entry_mapper.dart';
import 'package:water_tracker/features/home/domain/entities/water_entry.dart';
import 'package:water_tracker/features/home/domain/repositories/water_repository.dart';

class HiveWaterRepository implements WaterRepository {
  @override
  List<WaterEntry> getTodayEntries() {
    final now = DateTime.now();
    return HiveService.waterEntriesBox.values
        .where(
          (m) =>
              m.timestamp.year == now.year &&
              m.timestamp.month == now.month &&
              m.timestamp.day == now.day,
        )
        .map(WaterEntryMapper.toEntity)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  @override
  List<WaterEntry> getEntriesForDate(DateTime date) {
    return HiveService.waterEntriesBox.values
        .where(
          (m) =>
              m.timestamp.year == date.year &&
              m.timestamp.month == date.month &&
              m.timestamp.day == date.day,
        )
        .map(WaterEntryMapper.toEntity)
        .toList();
  }

  @override
  Future<void> addWaterEntry(WaterEntry entry) async {
    await HiveService.waterEntriesBox.add(WaterEntryMapper.toModel(entry));
  }

  @override
  Future<void> deleteEntry(WaterEntry entry) async {
    final model = HiveService.waterEntriesBox.values.firstWhere(
      (m) => m.timestamp == entry.timestamp && m.amountMl == entry.amountMl,
    );
    await model.delete();
  }

  @override
  Map<String, int> getDailyTotalsCache() => HiveService.getDailyTotalsCache();

  @override
  Future<void> updateDailyTotal(String dateKey, int totalMl) =>
      HiveService.updateDailyTotal(dateKey, totalMl);

  @override
  bool isCacheSeeded() => HiveService.isCacheSeeded();

  @override
  Future<void> seedDailyTotalsCache() async {
    final all = HiveService.waterEntriesBox.values.toList();
    final Map<String, int> cache = {};
    for (final m in all) {
      final key = AppDateUtils.dateKey(m.timestamp);
      cache[key] = (cache[key] ?? 0) + m.amountMl;
    }
    await HiveService.settingsBox.put(AppConstants.dailyTotalsCacheKey, cache);
    await HiveService.settingsBox.put(AppConstants.cacheSeededKey, true);
  }

  @override
  int getStreak() => HiveService.getStreak();

  @override
  String? getLastActiveDate() => HiveService.getLastActiveDate();

  @override
  Future<void> updateStreak(int count, String date) =>
      HiveService.updateStreak(count, date);
}
