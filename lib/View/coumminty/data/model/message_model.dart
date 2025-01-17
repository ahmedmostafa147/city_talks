import '../../domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  MessageModel({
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
  });

  // تحويل إلى Map
  @override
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

  // إنشاء من Map
  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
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

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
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

  // إنشاء من Entity

  factory MessageModel.fromEntity(MessageEntity entity) {
    return MessageModel(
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
    );
  }
}
