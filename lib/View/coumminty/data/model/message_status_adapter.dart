import 'package:hive/hive.dart';

import '../../domain/entities/message_entity.dart';

class MessageStatusAdapter extends TypeAdapter<MessageStatus> {
 @override
 final typeId = 8; // اختر رقم فريد

 @override
 MessageStatus read(BinaryReader reader) {
   return MessageStatus.values[reader.readByte()];
 }

 @override
 void write(BinaryWriter writer, MessageStatus obj) {
   writer.writeByte(obj.index);
 }
}

