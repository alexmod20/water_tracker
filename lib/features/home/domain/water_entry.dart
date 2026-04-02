import 'package:hive/hive.dart';

part 'water_entry.g.dart';

@HiveType(typeId: 0)
class WaterEntry extends HiveObject {
  @HiveField(0)
  int amountMl;

  @HiveField(1)
  DateTime timestamp;

  @HiveField(2)
  String label;

  @HiveField(3)
  String icon;

  WaterEntry({
    required this.amountMl,
    required this.timestamp,
    required this.label,
    required this.icon,
  });
}
