import 'package:city_talks/View/coumminty/presentation/widgets/chat_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/services/firebase_auth_service.dart';
import '../../../../../../injection_container.dart';
import '../../../../domain/entities/group_entity.dart';
import '../../../../domain/entities/message_entity.dart';
import '../../../widgets/chat_textfeild/chat_input_view.dart';
import '../message_group_cubit/group_messages_cubit.dart';

class GroupMessageViewBody extends StatelessWidget {
  final GroupEntity groupEntity;

  const GroupMessageViewBody({super.key, required this.groupEntity});

  @override
  Widget build(BuildContext context) {
    final ScrollController scrollController = ScrollController();
    return Column(
      children: [
        Expanded(
          child: BlocConsumer<GroupMessagesCubit, GroupMessagesState>(
            listener: (context, state) {
              if (state is GroupMessagesError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.errorMessage)),
                );
              }
            },
            builder: (context, state) {
              if (state is GroupMessagesLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is GroupMessagesError) {
                return Center(child: Text(state.errorMessage));
              } else if (state is GroupMessagesLoaded) {
                final messages = state.groupMessages;

                return messages.isEmpty
                    ? const Center(child: Text("No messages yet."))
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
                return const Center(child: Text("Something went wrong."));
              }
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: ChatInputView(
            onSendMessage: (String message, MessageType type,
                {String? mediaUrl, int? size}) {
              context
                  .read<GroupMessagesCubit>()
                  .sendTextMessage(message, groupEntity.id);
            },
          ),
        ),
      ],
    );
  }
}
