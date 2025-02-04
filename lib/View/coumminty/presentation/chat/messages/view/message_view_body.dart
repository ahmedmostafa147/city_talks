import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/services/firebase_auth_service.dart';
import '../../../../../../injection_container.dart';
import '../../../../../auth/domain/entites/auth_user_entites.dart';
import '../../../../domain/entities/message_entity.dart';
import '../../../widgets/chat_bubble.dart';
import '../../../widgets/chat_textfeild/chat_input_view.dart';
import '../cubit/messages_cubit.dart';

class MessageViewBody extends StatelessWidget {
  final AuthUserEntites user;

  const MessageViewBody({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    final ScrollController scrollController = ScrollController();
    return Scaffold(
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
                if (state is MessagesError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.errorMessage)),
                  );
                }
              },
              builder: (context, state) {
                if (state is MessagesLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is MessagesError) {
                  return Center(child: Text(state.errorMessage));
                } else if (state is MessagesLoaded) {
                  final messages = state.messages;

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    scrollController.animateTo(
                      0.0,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  });

                  return messages.isEmpty
                      ? const Center(child: Text("لا توجد رسائل بعد."))
                      : ListView.builder(
                          controller: scrollController,
                          reverse: true,
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final message = messages[index];
                            final isMe = message.senderId ==
                                sl<FirebaseAuthService>().getCurrentUser()!.uid;

                            return ChatBubble(
                              message: message,
                              isMe: isMe,
                            );
                          },
                        );
                } else {
                  return const Center(child: Text("حدث خطأ ما."));
                }
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ChatInputView(
              onSendMessage: (String message, MessageType type,
                  {String? mediaUrl, int? size}) {
                context.read<MessagesCubit>().sendTextMessage(message, user);
              },
            ),
          ),
        ],
      ),
    );
  }
}
