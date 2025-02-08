import '../../../auth/domain/entites/auth_user_entites.dart';
import '../../domain/entities/chat_entity.dart';

class ChatWithOtherUser {
  final ChatEntity chat;
  final AuthUserEntites? otherUser;

  ChatWithOtherUser({required this.chat, this.otherUser});

  @override
  String toString() {
    return 'ChatWithOtherUser(chat: $chat, otherUser: $otherUser)';
  }
}