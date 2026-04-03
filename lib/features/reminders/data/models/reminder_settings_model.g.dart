// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_settings_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReminderSettingsModelAdapter extends TypeAdapter<ReminderSettingsModel> {
  @override
  final int typeId = 1;

  @override
  ReminderSettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReminderSettingsModel(
      intervalMinutes: fields[0] as int,
      wakeUpTime: fields[1] as String,
      bedTime: fields[2] as String,
      isEnabled: fields[3] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, ReminderSettingsModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.intervalMinutes)
      ..writeByte(1)
      ..write(obj.wakeUpTime)
      ..writeByte(2)
      ..write(obj.bedTime)
      ..writeByte(3)
      ..write(obj.isEnabled);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderSettingsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
