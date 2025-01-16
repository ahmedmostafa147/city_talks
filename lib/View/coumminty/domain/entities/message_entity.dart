enum MessageType { text, image, voice, file }

enum MessageStatus { sending, sent, delivered, read, failed }

class MessageEntity {
  final String chatId;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime timestamp;
  final bool isRead;
  final MessageType type;
  MessageStatus status;
  final String? mediaUrl;
  final int? size;
  MessageEntity({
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

  Map<String, dynamic> toMap() {
    return {
      'chatId': chatId,
      'content': content,
      'senderId': senderId,
      'receiverId': receiverId,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isRead': isRead,
      'type': type.toString(),
      'status': status.toString(),
      'mediaUrl': mediaUrl,
      'size': size,
    };
  }

  factory MessageEntity.fromMap(Map<String, dynamic> map) {
    return MessageEntity(
      chatId: map['chatId'],
      content: map['content'],
      senderId: map['senderId'],
      receiverId: map['receiverId'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      isRead: map['isRead'] ?? false,
      type: MessageType.values.firstWhere(
        (e) => e.toString() == map['type'],
        orElse: () => MessageType.text,
      ),
      status: MessageStatus.values.firstWhere(
        (e) => e.toString() == map['status'],
        orElse: () => MessageStatus.sent,
      ),
      mediaUrl: map['mediaUrl'],
      size: map['size'],
    );
  }

  factory MessageEntity.fromJson(Map<String, dynamic> json) {
    return MessageEntity(
      chatId: json['chatId'],
      content: json['content'],
      senderId: json['senderId'],
      receiverId: json['receiverId'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp']),
      isRead: json['isRead'] ?? false,
      type: MessageType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => MessageType.text,
      ),
      status: MessageStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => MessageStatus.sent,
      ),
      mediaUrl: json['mediaUrl'],
      size: json['size'],
    );
  }
}
