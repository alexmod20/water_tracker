import 'package:water_tracker/core/database/hive_service.dart';
import 'package:water_tracker/features/settings/domain/repositories/presets_repository.dart';

class HivePresetsRepository implements PresetsRepository {
  @override
  List<int> getCustomPresets() => HiveService.getCustomPresets();

  @override
  Future<void> saveCustomPresets(List<int> presets) =>
      HiveService.saveCustomPresets(presets);
}
