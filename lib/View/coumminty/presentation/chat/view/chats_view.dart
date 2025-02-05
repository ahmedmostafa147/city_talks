import 'package:city_talks/View/coumminty/data/source/chat_local_data_source.dart';
import 'package:city_talks/View/coumminty/domain/repo/comunity_repo.dart';
import 'package:city_talks/View/coumminty/presentation/chat/widgets/chat_view_consumer.dart';
import 'package:city_talks/View/coumminty/presentation/chat/widgets/custom_appbar_chat_view.dart';
import 'package:city_talks/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../cubit/chats_cubit.dart';

class ChatView extends StatelessWidget {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChatCubit(
        sl<IMessageRepository>(),
        iChatRepository: sl<IChatRepository>(),
        firebaseAuthService: sl<FirebaseAuthService>(),
        chatLocalDataSource: sl<ChatLocalDataSource>(),
      )..streamChatUsers(),
      child: Scaffold(
        appBar: CustomAppBarChatView(title: 'Chats'),
        body: Column(
          children: [
            Expanded(child: ChatViewConsumer()),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            context.push('/allUserAvailable');
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
