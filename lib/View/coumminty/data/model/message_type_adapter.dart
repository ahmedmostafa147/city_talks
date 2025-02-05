import 'package:hive/hive.dart';

import '../../domain/entities/message_entity.dart';

class MessageTypeAdapter extends TypeAdapter<MessageType> {
  @override
  final typeId = 7; // اختر رقم فريد

  @override
  MessageType read(BinaryReader reader) {
    return MessageType.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, MessageType obj) {
    writer.writeByte(obj.index);
  }
}