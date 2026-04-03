import 'package:hive/hive.dart';

part 'water_entry_model.g.dart';

@HiveType(typeId: 0)
class WaterEntryModel extends HiveObject {
  @HiveField(0)
  int amountMl;

  @HiveField(1)
  DateTime timestamp;

  @HiveField(2)
  String label;

  @HiveField(3)
  String icon;

  WaterEntryModel({
    required this.amountMl,
    required this.timestamp,
    required this.label,
    required this.icon,
  });
}
