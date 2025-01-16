import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../../injection_container.dart';
import '../../../domain/entities/group_message_entity.dart';
import '../../group/message_group_cubit/group_messages_cubit.dart';

class GroupTextFieldMessage extends StatelessWidget {
  final String groupId;
  const GroupTextFieldMessage({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Type your message...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: () {
              final content = controller.text.trim();
              if (content.isNotEmpty) {
                final message = GroupMessageEntity(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  groupId: groupId,
                  content: content,
                  senderId: sl<FirebaseAuthService>().getCurrentUser()!.uid,
                  timestamp: DateTime.now(),
                  status: MessageGroupStatus.sent,
                );
                context.read<GroupMessagesCubit>().createGroupMessage(message);
                controller.clear();
              }
            },
          ),
        ],
      ),
    );
  }
}
