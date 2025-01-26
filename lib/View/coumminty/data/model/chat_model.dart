import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/chat_entity.dart';
import 'message_model.dart';

class ChatModel extends ChatEntity {
  const ChatModel({
    required super.chatId,
    required super.participants,
    required super.createdAt,
    super.lastMessage,
    super.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'chatId': chatId,
      'participants': participants,
      'createdAt': FieldValue.serverTimestamp(),
      'lastMessage': lastMessage != null
          ? MessageModel.fromEntity(lastMessage!).toMap()
          : null,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory ChatModel.fromMap(Map<String, dynamic> map) {
    DateTime parseTimestamp(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      } else if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return DateTime.now();
    }

    return ChatModel(
      chatId: map['chatId']?.toString() ?? '',
      participants: List<String>.from(map['participants'] ?? []),
      createdAt: parseTimestamp(map['createdAt']),
      updatedAt:
          map['updatedAt'] != null ? parseTimestamp(map['updatedAt']) : null,
      lastMessage: map['lastMessage'] != null
          ? MessageModel.fromMap(map['lastMessage'])
          : null,
    );
  }

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel.fromMap(json); // استخدام fromMap مباشرةً
  }

  factory ChatModel.fromEntity(ChatEntity entity) {
    return ChatModel(
      chatId: entity.chatId,
      participants: entity.participants,
      createdAt: entity.createdAt,
      lastMessage: entity.lastMessage,
      updatedAt: entity.updatedAt,
    );
  }
}
