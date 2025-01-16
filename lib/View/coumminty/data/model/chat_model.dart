import '../../domain/entities/chat_entity.dart';
import 'message_model.dart';

class ChatModel extends ChatEntity {
  ChatModel({
    required super.chatId,
    required super.participants,
    required super.createdAt,
    required super.lastMessage,
  });

  // تحويل إلى Map
  Map<String, dynamic> toMap() {
    return {
      'chatId': chatId,
      'participants': participants,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'lastMessage': lastMessage?.toMap(),
    };
  }

  // إنشاء من Map
  factory ChatModel.fromMap(Map<String, dynamic> map) {
    return ChatModel(
      chatId: map['chatId'],
      participants: List<String>.from(map['participants']),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
      lastMessage: MessageModel.fromMap(map['lastMessage']),
    );
  }

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      chatId: json['chatId'],
      participants: List<String>.from(json['participants']),
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']),
      lastMessage: MessageModel.fromJson(json['lastMessage']),
    );
  }

  factory ChatModel.fromEntity(ChatEntity entity) {
    return ChatModel(
      chatId: entity.chatId,
      participants: entity.participants,
      createdAt: entity.createdAt,
      lastMessage: entity.lastMessage,
    );
  }
}
