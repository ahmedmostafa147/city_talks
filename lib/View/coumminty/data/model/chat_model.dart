import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/chat_entity.dart';
import 'message_model.dart';

class ChatModel extends ChatEntity {
  ChatModel({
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
      'lastMessage': lastMessage?.toMap(),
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
    return ChatModel(
      chatId: json['chatId']?.toString() ?? '',
      participants: List<String>.from(json['participants'] ?? []),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
          json['createdAt'] ?? DateTime.now().millisecondsSinceEpoch),
      updatedAt: json['updatedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['updatedAt'])
          : null,
      lastMessage: json['lastMessage'] != null
          ? MessageModel.fromEntity(json['lastMessage'])
          : null,
    );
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
