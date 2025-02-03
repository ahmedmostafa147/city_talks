import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/group_message_entity.dart';
import '../../domain/entities/message_entity.dart';

class MessageStatusIcon extends StatelessWidget {
  final dynamic status; // يمكن أن يكون MessageStatus أو MessageGroupStatus
  final Color iconColor;

  const MessageStatusIcon({
    super.key,
    required this.status,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    if (status is MessageStatus) {
      switch (status as MessageStatus) {
        case MessageStatus.sent:
          return const Icon(Icons.done, size: 12, color: AppColors.white);
        case MessageStatus.delivered:
          return const Icon(Icons.done_all, size: 12, color: AppColors.white);
        case MessageStatus.read:
          return const Icon(Icons.done_all, size: 12, color: Colors.blue);
        case MessageStatus.failed:
          return const Icon(Icons.error_outline, size: 12, color: Colors.red);
        case MessageStatus.sending:
          return const Icon(Icons.access_time,
              size: 12, color: AppColors.white);
      }
    } else if (status is MessageGroupStatus) {
      switch (status as MessageGroupStatus) {
        case MessageGroupStatus.sent:
          return const Icon(Icons.done, size: 12, color: AppColors.white);
        case MessageGroupStatus.delivered:
          return const Icon(Icons.done_all, size: 12, color: AppColors.white);
        case MessageGroupStatus.read:
          return const Icon(Icons.done_all, size: 12, color: Colors.blue);
        case MessageGroupStatus.failed:
          return const Icon(Icons.error_outline, size: 12, color: Colors.red);
        case MessageGroupStatus.sending:
          return const Icon(Icons.access_time,
              size: 12, color: AppColors.white);
      }
    }
    return const SizedBox.shrink();
  }
}
