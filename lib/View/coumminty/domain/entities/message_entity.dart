enum MessageType { text, image, voice, file }

enum MessageStatus { sending, sent, delivered, read, failed }

class MessageEntity {
  final String id;
  final String content;
  final String senderId;
  final String receiverId;
  final DateTime timestamp;
  final bool isRead;
  final MessageType type;
  MessageStatus status;
  final String? mediaUrl;
  final int? size;
  MessageEntity({
    required this.id,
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
}
