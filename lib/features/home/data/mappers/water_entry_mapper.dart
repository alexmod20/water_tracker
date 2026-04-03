import 'package:water_tracker/features/home/data/models/water_entry_model.dart';
import 'package:water_tracker/features/home/domain/entities/water_entry.dart';

class WaterEntryMapper {
  static WaterEntry toEntity(WaterEntryModel model) => WaterEntry(
    amountMl: model.amountMl,
    timestamp: model.timestamp,
    label: model.label,
    icon: model.icon,
  );

  static WaterEntryModel toModel(WaterEntry entity) => WaterEntryModel(
    amountMl: entity.amountMl,
    timestamp: entity.timestamp,
    label: entity.label,
    icon: entity.icon,
  );
}
