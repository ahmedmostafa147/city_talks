import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  MessageModel({
    required super.id,
    required super.chatId,
    required super.content,
    required super.senderId,
    required super.receiverId,
    required super.timestamp,
    required super.isRead,
    required super.type,
    required super.status,
    super.mediaUrl,
    super.size,
    this.isImportant = false,
  });

  @override
  final bool isImportant;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chatId': chatId,
      'senderId': senderId,
      'receiverId': receiverId,
      'content': content,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': isRead,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'mediaUrl': mediaUrl,
      'size': size,
      'isImportant': isImportant,
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    DateTime parseTimestamp(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      } else if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return DateTime.now();
    }

    return MessageModel(
      id: map['id']?.toString() ?? '',
      chatId: map['chatId']?.toString() ?? '',
      senderId: map['senderId']?.toString() ?? '',
      receiverId: map['receiverId']?.toString() ?? '',
      content: map['content']?.toString() ?? '',
      timestamp: parseTimestamp(map['timestamp']),
      isRead: map['isRead'] ?? false,
      type: MessageType.values.firstWhere(
        (e) => e.toString().split('.').last == (map['type'] ?? 'text'),
        orElse: () => MessageType.text,
      ),
      status: MessageStatus.values.firstWhere(
        (e) => e.toString().split('.').last == (map['status'] ?? 'sending'),
        orElse: () => MessageStatus.sending,
      ),
      mediaUrl: map['mediaUrl'],
      size: map['size'],
      isImportant: map['isImportant'] ?? false,
    );
  }

  factory MessageModel.fromEntity(MessageEntity entity) {
    return MessageModel(
      id: entity.id,
      chatId: entity.chatId,
      content: entity.content,
      senderId: entity.senderId,
      receiverId: entity.receiverId,
      timestamp: entity.timestamp,
      isRead: entity.isRead,
      type: entity.type,
      status: entity.status,
      mediaUrl: entity.mediaUrl,
      size: entity.size,
      isImportant: entity.isImportant,
    );
  }
}
