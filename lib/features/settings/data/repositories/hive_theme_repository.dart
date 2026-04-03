import 'package:water_tracker/core/database/hive_service.dart';
import 'package:water_tracker/features/settings/domain/repositories/theme_repository.dart';

class HiveThemeRepository implements ThemeRepository {
  @override
  String getThemeMode() => HiveService.getThemeMode();

  @override
  Future<void> setThemeMode(String mode) => HiveService.setThemeMode(mode);
}
