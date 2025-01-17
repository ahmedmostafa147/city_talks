import 'package:city_talks/View/coumminty/domain/entities/chat_entity.dart';
import 'package:city_talks/core/utils/functions.dart';
import 'package:flutter/material.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../../injection_container.dart';
import '../../../../auth/domain/entites/auth_user_entites.dart';
import '../../../domain/entities/message_entity.dart';
import '../../widgets/chat_text_field.dart';
import '../cubit/messages_cubit.dart';

class NoChatWidget extends StatelessWidget {
  final AuthUserEntites user;

  const NoChatWidget({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Expanded(
          child: Center(
            child: Text(
              "لا توجد محادثة سابقة مع هذا المستخدم.",
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            "أرسل رسالة ترحيبية لبدء المحادثة!",
            style: TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: ChatInputWidget(
                  onSendMessage: _handleSendMessage,
                  onStartRecording: () {},
                  onStopRecording: () {},
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handleSendMessage(String message) {
    final currentUserId = sl<FirebaseAuthService>().getCurrentUser()!.uid;
    final chatId = createChatId(currentUserId, user.uId);

    final messageEntity = MessageEntity(
      content: message,
      senderId: currentUserId,
      receiverId: user.uId,
      chatId: chatId,
      isRead: false,
      timestamp: DateTime.now(),
      type: MessageType.text,
      status: MessageStatus.sent,
    );

    final chatEntity = ChatEntity(
      chatId: chatId,
      participants: [currentUserId, user.uId],
      createdAt: DateTime.now(),
      lastMessage: messageEntity,
    );

    sl<MessagesCubit>().sendMessage(
      messageEntity: messageEntity,
      chat: chatEntity,
    );
  }
}
