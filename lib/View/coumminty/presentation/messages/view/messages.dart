import 'package:city_talks/View/coumminty/domain/entities/chat_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../../injection_container.dart';
import '../../../../auth/domain/entites/auth_user_entites.dart';
import '../../widgets/chat_bubble.dart';
import '../../widgets/chat_text_field.dart';
import '../cubit/messages_cubit.dart';

class MessagesView extends StatelessWidget {
  final AuthUserEntites user;
  final ChatEntity? chatEntity;

  const MessagesView({
    super.key,
    required this.user,
    required this.chatEntity,
  });

  @override
  Widget build(BuildContext context) {
    final currentUserId = sl<FirebaseAuthService>().getCurrentUser()!.uid;

    return BlocProvider(
      create: (context) => sl<MessagesCubit>()..loadMessages(chat: chatEntity!),
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              CircleAvatar(
                backgroundImage:
                    user.imageUrl != null ? NetworkImage(user.imageUrl!) : null,
                child: user.imageUrl == null
                    ? Text(user.name[0].toUpperCase())
                    : null,
              ),
              const SizedBox(width: 10),
              Text(user.name),
            ],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocConsumer<MessagesCubit, MessagesState>(
                listener: (context, state) {
                  if (state is MessagesLoaded) {}
                },
                builder: (context, state) {
                  if (state is MessagesLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is MessagesLoaded) {
                    final messages = state.messages;
                    if (messages.isEmpty) {
                      return const Center(
                        child: Text("No messages yet."),
                      );
                    }
                    return ListView.builder(
                      reverse: true,
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        final isMe = message.senderId == currentUserId;
                        return ChatBubble(
                          message: message,
                          isMe: isMe,
                        );
                      },
                    );
                  } else if (state is MessagesError) {
                    return Center(
                      child: Text(
                        "Error: ${state.errorMessage}",
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  } else {
                    return const Center(child: Text("No messages available."));
                  }
                },
              ),
            ),
            const SizedBox(height: 10),
            BlocBuilder<MessagesCubit, MessagesState>(
              builder: (context, state) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: ChatInputWidget(
                          onSendMessage: (message) {},
                          onStartRecording: () {},
                          onStopRecording: () {},
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
