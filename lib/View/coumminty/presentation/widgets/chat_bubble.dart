import 'package:city_talks/core/utils/functions.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/message_entity.dart';

class ChatBubble extends StatelessWidget {
  final MessageEntity message;
  final bool isMe;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isMe,
  });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final bubbleColor = isMe
        ? (isDarkMode
            ? AppColors.chatBubbleSentDark
            : AppColors.chatBubbleSentLight)
        : (isDarkMode
            ? AppColors.chatBubbleReceivedDark
            : AppColors.chatBubbleReceivedLight);

    final textColor = isMe
        ? AppColors.white
        : (isDarkMode ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);

    return Dismissible(
        key: ValueKey(message.id),
        direction:
            isMe ? DismissDirection.endToStart : DismissDirection.startToEnd,
        onDismissed: (direction) {
          // Handle dismiss action (e.g., delete message)
        },
        background: Container(
          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
          color: Colors.red,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Icon(
            Icons.delete,
            color: Colors.white,
          ),
        ),
        child: Align(
          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
          child: GestureDetector(
            onTap: () {},
            onLongPress: () {},
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: isDarkMode ? Colors.black26 : Colors.grey.shade300,
                    blurRadius: 4,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      message.content,
                      style: AppTextStyles.bodyLarge().copyWith(
                          color: textColor, fontWeight: FontWeight.w800),
                      maxLines: null,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    formatMessageTime(message.timestamp),
                    style: TextStyle(
                      fontSize: 10,
                      color: isDarkMode
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  _buildMessageStatusIcon(message.status, context),
                ],
              ),
            ),
          ),
        ));
  }

  Widget _buildMessageStatusIcon(MessageStatus status, BuildContext context) {
    switch (status) {
      case MessageStatus.sending:
        return const Icon(Icons.access_time, size: 12, color: Colors.white);
      case MessageStatus.sent:
        return const Icon(Icons.done, size: 12, color: AppColors.white);
      case MessageStatus.delivered:
        return const Icon(Icons.done_all, size: 12, color: AppColors.white);
      case MessageStatus.read:
        return const Icon(Icons.done_all, size: 12, color: Colors.blue);
      case MessageStatus.failed:
        return const Icon(Icons.error, size: 12, color: Colors.red);
    }
  }
}
