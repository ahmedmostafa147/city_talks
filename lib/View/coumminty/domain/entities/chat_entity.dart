import 'message_entity.dart';

class ChatEntity {
  final String chatId;
  final List<String> participants;
  final DateTime createdAt;
  final MessageEntity? lastMessage;
  final DateTime? updatedAt;

  ChatEntity({
    required this.chatId,
    required this.participants,
    required this.createdAt,
    this.lastMessage,
    this.updatedAt,
  });

  
}
