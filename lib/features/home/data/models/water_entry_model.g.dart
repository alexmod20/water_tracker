// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'water_entry_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WaterEntryModelAdapter extends TypeAdapter<WaterEntryModel> {
  @override
  final int typeId = 0;

  @override
  WaterEntryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WaterEntryModel(
      amountMl: fields[0] as int,
      timestamp: fields[1] as DateTime,
      label: fields[2] as String,
      icon: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, WaterEntryModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.amountMl)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.label)
      ..writeByte(3)
      ..write(obj.icon);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WaterEntryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
