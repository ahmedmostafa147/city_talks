import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/group_message_entity.dart';

class MessageBubbleGroup extends StatelessWidget {
  final GroupMessageEntity message;
  final bool isMe;

  const MessageBubbleGroup({
    super.key,
    required this.message,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMe
              ? AppColors.chatBubbleSentDark
              : AppColors.chatBubbleReceivedLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.content,
              style: TextStyle(
                color: isMe ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildMessageStatusIcon(message.status),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageStatusIcon(MessageGroupStatus status) {
    switch (status) {
      case MessageGroupStatus.sent:
        return const Icon(Icons.done, size: 12, color: AppColors.white);
      case MessageGroupStatus.delivered:
        return const Icon(Icons.done_all, size: 12, color: AppColors.white);
      case MessageGroupStatus.read:
        return const Icon(Icons.done_all, size: 12, color: Colors.blue);
      case MessageGroupStatus.failed:
        return const Icon(Icons.error_outline, size: 12, color: Colors.red);

      case MessageGroupStatus.sending:
        return const Icon(Icons.access_time, size: 12, color: AppColors.white);
    }
  }
}
