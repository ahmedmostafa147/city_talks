import '../../domain/entities/chat_entity.dart';
import '../../domain/entities/message_entity.dart';
import 'message_model.dart';

class ChatModel extends ChatEntity {
  ChatModel({
    required super.id,
    required super.message,
    required super.lastMessage,
    required super.unreadCount,
  });

  // تحويل إلى Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'message': (message as MessageModel).toMap(),
      'lastMessage': (lastMessage as MessageModel).toMap(),
      'unreadCount': unreadCount,
    };
  }

  // إنشاء من Map
  factory ChatModel.fromMap(Map<String, dynamic> map) {
    return ChatModel(
      id: map['id'],
      message: MessageModel.fromMap(map['message']),
      lastMessage: MessageModel.fromMap(map['lastMessage']),
      unreadCount: map['unreadCount'] ?? 0,
    );
  }
}
