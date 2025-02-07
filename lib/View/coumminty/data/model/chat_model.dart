import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/chat_entity.dart';
import '../../domain/entities/message_entity.dart';
import 'message_model.dart';

part 'chat_model.g.dart';

@HiveType(typeId: 1)
class ChatModel extends ChatEntity {
  @HiveField(0)
  @override
  final String chatId;

  @HiveField(1)
  @override
  final List<String> participants;

  @HiveField(2)
  @override
  final DateTime createdAt;

  @HiveField(3)
  @override
  final MessageModel? lastMessage;

  @HiveField(4)
  @override
  final DateTime? updatedAt;

  ChatModel({
    required this.chatId,
    required this.participants,
    required this.createdAt,
    this.lastMessage,
    this.updatedAt,
  }) : super(
          chatId: chatId,
          participants: participants,
          createdAt: createdAt,
          lastMessage: lastMessage,
          updatedAt: updatedAt,
        );

  Map<String, dynamic> toMap() {
    return {
      'chatId': chatId,
      'participants': participants,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'lastMessage': lastMessage?.toMap(),
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
    };
  }

  factory ChatModel.fromMap(Map<String, dynamic> map) {
    DateTime parseTimestamp(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      } else if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      throw FormatException('Invalid timestamp format');
    }

    return ChatModel(
      chatId: map['chatId']?.toString() ?? '',
      participants:
          List<String>.from(map['participants'].map((e) => e.toString())),
      createdAt: parseTimestamp(map['createdAt']),
      updatedAt:
          map['updatedAt'] != null ? parseTimestamp(map['updatedAt']) : null,
      lastMessage: map['lastMessage'] != null
          ? MessageModel.fromMap(map['lastMessage'])
          : null,
    );
  }

  @override
  ChatEntity copyWith({
    String? chatId,
    List<String>? participants,
    DateTime? createdAt,
    MessageEntity? lastMessage,
    DateTime? updatedAt,
    int? unreadCount,
  }) {
    return ChatModel(
      chatId: chatId ?? this.chatId,
      participants: participants ?? this.participants,
      createdAt: createdAt ?? this.createdAt,
      lastMessage: lastMessage != null
          ? MessageModel.fromEntity(lastMessage)
          : this.lastMessage,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel.fromMap(json);
  }

  factory ChatModel.fromEntity(ChatEntity entity) {
    return ChatModel(
      chatId: entity.chatId,
      participants: entity.participants,
      createdAt: entity.createdAt,
      lastMessage: entity.lastMessage != null
          ? MessageModel.fromEntity(entity.lastMessage!)
          : null,
      updatedAt: entity.updatedAt,
    );
  }

  ChatEntity toEntity() {
    return ChatEntity(
      chatId: chatId,
      participants: participants,
      createdAt: createdAt,
      lastMessage: lastMessage?.toEntity(),
      updatedAt: updatedAt,
    );
  }
}
