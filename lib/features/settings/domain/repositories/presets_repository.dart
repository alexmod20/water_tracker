abstract interface class PresetsRepository {
  List<int> getCustomPresets();
  Future<void> saveCustomPresets(List<int> presets);
}
