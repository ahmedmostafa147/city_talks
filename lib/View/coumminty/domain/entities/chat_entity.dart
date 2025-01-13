import 'message_entity.dart';

class ChatEntity {
  final String id;
  final MessageEntity message;
  final MessageEntity lastMessage;
  final int unreadCount;

  ChatEntity({
    required this.id,
    required this.message,
    required this.lastMessage,
    required this.unreadCount,
  });

 
}
