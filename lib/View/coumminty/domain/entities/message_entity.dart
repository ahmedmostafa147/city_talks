import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageType { text, image, voice, file }

enum MessageStatus { sending, sent, delivered, read, failed }

class MessageEntity {
  final String id;
  final String chatId;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime timestamp; // إضافة timestamp مرة أخرى
  final bool isRead;
  final MessageType type;
  MessageStatus status;
  final String? mediaUrl;
  final int? size;
  final bool isImportant;

  MessageEntity({
    required this.id,
    required this.chatId,
    required this.content,
    required this.senderId,
    required this.receiverId,
    required this.timestamp,
    required this.isRead,
    required this.type,
    required this.status,
    this.mediaUrl,
    this.size,
    this.isImportant = false,
  });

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

  factory MessageEntity.fromMap(Map<String, dynamic> map) {
    DateTime parseTimestamp(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      } else if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return DateTime.now();
    }

    return MessageEntity(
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
}
