import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/services/firebase_auth_service.dart';
import '../../../../../../injection_container.dart';
import '../../../../../auth/domain/entites/auth_user_entites.dart';
import '../../../../domain/repo/comunity_repo.dart';
import '../../../widgets/chat_text_field.dart';
import '../cubit/messages_cubit.dart';

class NoChatWidget extends StatelessWidget {
  final AuthUserEntites user;

  const NoChatWidget({
    super.key,
    required this.user,
  });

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
          child: Row(children: [
            BlocProvider(
              create: (context) => MessagesCubit(
                messageRepository: sl<MessageRepository>(),
                firebaseAuthService: sl<FirebaseAuthService>(),
              ),
              child: Expanded(
                child: Builder(builder: (context) {
                  return ChatInputWidget(
                    onSendMessage: (message) {
                      context
                          .read<MessagesCubit>()
                          .sendTextMessage(message, user);
                    },
                    onStartRecording: () {},
                    onStopRecording: () {},
                  );
                }),
              ),
            )
          ]),
        ),
      ],
    );
  }
}
