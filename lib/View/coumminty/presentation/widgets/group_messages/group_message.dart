import 'dart:developer';

import 'package:city_talks/View/coumminty/domain/entities/group_entity.dart';
import 'package:city_talks/View/coumminty/domain/entities/group_message_entity.dart';
import 'package:city_talks/View/coumminty/presentation/widgets/group_messages/group_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../injection_container.dart';
import '../../group/message_group_cubit/group_messages_cubit.dart';
import 'group_text_field_message.dart';
import 'messag_buble_group.dart';

class GroupMessageView extends StatelessWidget {
  final GroupEntity groupEntity;

  const GroupMessageView({super.key, required this.groupEntity});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = sl<GroupMessagesCubit>();
        cubit.getGroupMessages(groupEntity.id);
        return cubit;
      },
      child: _GroupMessageContent(groupEntity: groupEntity),
    );
  }
}

class _GroupMessageContent extends StatelessWidget {
  final GroupEntity groupEntity;
  const _GroupMessageContent({required this.groupEntity});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: GroupHeader(name: groupEntity.name)),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<GroupMessagesCubit, GroupMessagesState>(
              builder: (context, state) {
                if (state is GroupMessagesLoaded) {
                  return ListView.builder(
                    reverse: true,
                    itemCount: state.groupMessages.length,
                    itemBuilder: (context, index) {
                      final message = state.groupMessages[index];
                      final isMe = message.senderId ==
                          sl<FirebaseAuthService>().getCurrentUser()!.uid;
                      return MessageBubbleGroup(
                        isMe: isMe,
                        message: message,
                      );
                    },
                  );
                }
                return const Center(child: Text('Start chatting now!'));
              },
            ),
          ),
          GroupTextFieldMessage(
            groupId: groupEntity.id,
          ),
        ],
      ),
    );
  }
}
