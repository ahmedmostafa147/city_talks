import 'package:city_talks/View/coumminty/domain/entities/group_message_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/services/firebase_auth_service.dart';
import '../../../../../../injection_container.dart';
import '../../../../domain/entities/group_entity.dart';
import '../../../../domain/entities/message_entity.dart';
import '../../../../domain/repo/group_repo.dart';
import '../../../widgets/chat_textfeild/chat_input_view.dart';
import '../message_group_cubit/group_messages_cubit.dart';

class NoGroupChatStarted extends StatelessWidget {
  final GroupEntity groupEntity;

  const NoGroupChatStarted({super.key, required this.groupEntity});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Expanded(
          child: Center(
            child: Text(
              "لا توجد محادثة سابقة في هذه المجموعة.",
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
          child: Row(children: [
            BlocProvider(
              create: (context) => GroupMessagesCubit(
                iGroupMessagesRepository: sl<IGroupMessageRepository>(),
                firebaseAuthService: sl<FirebaseAuthService>(),
              ),
              child: Expanded(
                child: Builder(builder: (context) {
                  return ChatInputView(
                      onSendMessage: (String message, MessageType type,
                          {String? mediaUrl, int? size}) {});
                }),
              ),
            )
          ]),
        ),
      ],
    );
  }
}
