import 'package:water_tracker/core/database/hive_service.dart';
import 'package:water_tracker/features/settings/domain/repositories/user_settings_repository.dart';

class HiveUserSettingsRepository implements UserSettingsRepository {
  @override
  String getUserName() => HiveService.getUserName();

  @override
  Future<void> setUserName(String name) => HiveService.setUserName(name);

  @override
  bool hasCompletedOnboarding() => HiveService.hasCompletedOnboarding();

  @override
  Future<void> setOnboardingComplete() => HiveService.setOnboardingComplete();
}
