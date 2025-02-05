import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import '../../domain/entities/message_entity.dart';

part 'message_model.g.dart';

@HiveType(typeId: 0)
class MessageModel extends MessageEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String chatId;

  @HiveField(2)
  final String senderId;

  @HiveField(3)
  final String receiverId;

  @HiveField(4)
  final String content;

  @HiveField(5)
  final DateTime timestamp;

  @HiveField(6)
  final bool isRead;

  @HiveField(7)
  final int typeIndex;

  @HiveField(8)
  final int statusIndex;

  @HiveField(9)
  final String? mediaUrl;

  @HiveField(10)
  final int? size;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.timestamp,
    required this.isRead,
    required MessageType type,
    required MessageStatus status,
    this.mediaUrl,
    this.size,
  })  : typeIndex = type.index,
        statusIndex = status.index,
        super(
          id: id,
          chatId: chatId,
          senderId: senderId,
          receiverId: receiverId,
          content: content,
          timestamp: timestamp,
          isRead: isRead,
          type: type,
          status: status,
          mediaUrl: mediaUrl,
          size: size,
        );

  MessageType get type => MessageType.values[typeIndex];

  MessageStatus get status => MessageStatus.values[statusIndex];

  MessageModel copyWith({
    String? id,
    String? chatId,
    String? senderId,
    String? receiverId,
    String? content,
    DateTime? timestamp,
    bool? isRead,
    MessageType? type,
    MessageStatus? status,
    String? mediaUrl,
    int? size,
  }) {
    return MessageModel(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
      status: status ?? this.status,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      size: size ?? this.size,
    );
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
      id: map['id'],
      chatId: map['chatId'],
      senderId: map['senderId'],
      receiverId: map['receiverId'],
      content: map['content'],
      timestamp: parseTimestamp(map['timestamp']),
      isRead: map['isRead'] ?? false,
      type: MessageType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => MessageType.text,
      ),
      status: MessageStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => MessageStatus.sending,
      ),
      mediaUrl: map['mediaUrl'],
      size: map['size'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chatId': chatId,
      'senderId': senderId,
      'receiverId': receiverId,
      'content': content,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isRead': isRead,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'mediaUrl': mediaUrl,
      'size': size,
    };
  }

  factory MessageModel.fromEntity(MessageEntity entity) {
    return MessageModel(
      id: entity.id,
      chatId: entity.chatId,
      senderId: entity.senderId,
      receiverId: entity.receiverId,
      content: entity.content,
      timestamp: entity.timestamp,
      isRead: entity.isRead,
      type: entity.type,
      status: entity.status,
      mediaUrl: entity.mediaUrl,
      size: entity.size,
    );
  }

  MessageEntity toEntity() {
    return MessageEntity(
      id: id,
      chatId: chatId,
      senderId: senderId,
      receiverId: receiverId,
      content: content,
      timestamp: timestamp,
      isRead: isRead,
      type: type,
      status: status,
      mediaUrl: mediaUrl,
      size: size,
    );
  }
}
