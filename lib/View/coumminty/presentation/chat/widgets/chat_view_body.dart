import 'package:city_talks/View/auth/domain/entites/auth_user_entites.dart';
import 'package:city_talks/View/coumminty/domain/entities/chat_entity.dart';
import 'package:city_talks/View/coumminty/presentation/chat/widgets/chat_tille_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ChatViewBody extends StatelessWidget {
  final List<ChatEntity> chat;
  final List<AuthUserEntites> users;

  const ChatViewBody({
    super.key,
    required this.chat,
    required this.users,
  });

  @override
  Widget build(BuildContext context) {
    print("📌 chat length: ${chat.length}, users length: ${users.length}");

    if (chat.isEmpty) {
      return const Center(child: Text("No chats available."));
    }

    return ListView.builder(
      itemCount: chat.length,
      itemBuilder: (context, index) {
        final chatEntity = chat[index];
        final user =
            users.isNotEmpty && index < users.length ? users[index] : null;

        return user != null
            ? ChatTile(
                user: user,
                chat: chatEntity,
                onTap: () {
                  context.push('/messagesView', extra: {
                    'user': user,
                    'chatEntity': chatEntity,
                  });
                },
              )
            : SizedBox.shrink();
      },
    );
  }
}
