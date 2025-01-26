// utils/message_status_helper.dart

import 'package:flutter/material.dart';

import '../../domain/entities/message_entity.dart';

class MessageStatusIcon extends StatelessWidget {
  final MessageStatus status;
  final Color iconColor;

  const MessageStatusIcon({
    super.key,
    required this.status,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case MessageStatus.sending:
        return Icon(Icons.access_time, size: 12, color: iconColor);
      case MessageStatus.sent:
        return Icon(Icons.check, size: 12, color: iconColor);
      case MessageStatus.delivered:
        return Icon(Icons.done_all, size: 12, color: iconColor);
      case MessageStatus.read:
        return Icon(Icons.done_all, size: 12, color: Colors.blue);
      case MessageStatus.failed:
        return Icon(Icons.error_outline, size: 12, color: Colors.red);
    }
  }
}
