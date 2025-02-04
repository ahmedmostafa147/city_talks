// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_message_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GroupMessageModelAdapter extends TypeAdapter<GroupMessageModel> {
  @override
  final int typeId = 2;

  @override
  GroupMessageModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GroupMessageModel(
      id: fields[0] as String,
      groupId: fields[1] as String,
      content: fields[2] as String,
      senderId: fields[3] as String,
      timestamp: fields[4] as DateTime,
      status: fields[5] as MessageGroupStatus,
      mediaUrl: fields[6] as String?,
      type: fields[7] as MessageGroupType,
      readBy: (fields[8] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, GroupMessageModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.groupId)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.senderId)
      ..writeByte(4)
      ..write(obj.timestamp)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.mediaUrl)
      ..writeByte(7)
      ..write(obj.type)
      ..writeByte(8)
      ..write(obj.readBy);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GroupMessageModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
