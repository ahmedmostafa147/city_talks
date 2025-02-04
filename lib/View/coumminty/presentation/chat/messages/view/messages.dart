import 'package:city_talks/View/coumminty/presentation/chat/messages/view/message_view_body.dart';

import '../../../../data/source/message_local_data_source.dart';
import '../../../../domain/entities/chat_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/services/firebase_auth_service.dart';
import '../../../../../../injection_container.dart';
import '../../../../../auth/domain/entites/auth_user_entites.dart';
import '../../../../domain/repo/comunity_repo.dart';
import '../cubit/messages_cubit.dart';
import '../widgets/no_chat_started.dart';

class MessagesView extends StatelessWidget {
  final AuthUserEntites user;
  final ChatEntity? chatEntity;

  const MessagesView({
    super.key,
    required this.user,
    required this.chatEntity,
  });

  @override
  Widget build(BuildContext context) {
    if (chatEntity == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(user.name),
        ),
        body: NoChatWidget(
          user: user,
        ),
      );
    }

    return BlocProvider(
      create: (context) => MessagesCubit(
        iMessageRepository: sl<IMessageRepository>(),
        firebaseAuthService: sl<FirebaseAuthService>(),
        localDataSource:
            sl<MessageLocalDataSource>(), // استخدم dependency injection
      )..loadMessages(chat: chatEntity!), // تحميل الرسائل المحلية أولاً
      child: MessageViewBody(
        user: user,
      ),
    );
  }
}
