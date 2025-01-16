import 'message_entity.dart';

class ChatEntity {
  final String chatId;
  final List<String> participants;
  final DateTime createdAt;
  final MessageEntity? lastMessage;

  ChatEntity({
    required this.chatId,
    required this.participants,
    required this.createdAt,
    required this.lastMessage,
  });
}
