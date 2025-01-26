import 'package:equatable/equatable.dart';

enum MessageType { text, image, video, voice, file }

enum MessageStatus { sending, sent, delivered, read, failed }

class MessageEntity extends Equatable {
  final String id;
  final String chatId;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime timestamp;
  final bool isRead;
  final MessageType type;
  final MessageStatus status;
  final String? mediaUrl;
  final int? size;

  const MessageEntity({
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
  });

  @override
  List<Object?> get props => [
        id,
        chatId,
        senderId,
        receiverId,
        content,
        timestamp,
        isRead,
        type,
        status,
        mediaUrl,
        size,
      ];

  // دالة copyWith لتحديث الحالة
  MessageEntity copyWith({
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
    return MessageEntity(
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
}
