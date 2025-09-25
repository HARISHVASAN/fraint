// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 1;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserModel(
      id: fields[0] as String,
      name: fields[1] as String,
      phoneNumber: fields[2] as String,
      email: fields[3] as String,
      role: fields[4] as String,
      designation: fields[5] as String,
      phcId: fields[6] as String,
      phcName: fields[7] as String,
      district: fields[8] as String,
      state: fields[9] as String,
      village: fields[10] as String,
      registrationDate: fields[11] as DateTime,
      isActive: fields[12] as bool,
      syncStatus: fields[13] as String,
      lastLogin: fields[14] as DateTime,
      profileImageUrl: fields[15] as String,
      assignedVillages: (fields[16] as List).cast<String>(),
      supervisorId: fields[17] as String,
      supervisorName: fields[18] as String,
      permissions: (fields[19] as Map).cast<String, dynamic>(),
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(20)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.phoneNumber)
      ..writeByte(3)
      ..write(obj.email)
      ..writeByte(4)
      ..write(obj.role)
      ..writeByte(5)
      ..write(obj.designation)
      ..writeByte(6)
      ..write(obj.phcId)
      ..writeByte(7)
      ..write(obj.phcName)
      ..writeByte(8)
      ..write(obj.district)
      ..writeByte(9)
      ..write(obj.state)
      ..writeByte(10)
      ..write(obj.village)
      ..writeByte(11)
      ..write(obj.registrationDate)
      ..writeByte(12)
      ..write(obj.isActive)
      ..writeByte(13)
      ..write(obj.syncStatus)
      ..writeByte(14)
      ..write(obj.lastLogin)
      ..writeByte(15)
      ..write(obj.profileImageUrl)
      ..writeByte(16)
      ..write(obj.assignedVillages)
      ..writeByte(17)
      ..write(obj.supervisorId)
      ..writeByte(18)
      ..write(obj.supervisorName)
      ..writeByte(19)
      ..write(obj.permissions);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
