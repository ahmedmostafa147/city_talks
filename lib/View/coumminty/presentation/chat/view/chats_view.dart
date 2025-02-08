import 'package:city_talks/View/coumminty/domain/repo/comunity_repo.dart';
import 'package:city_talks/View/coumminty/presentation/chat/widgets/custom_appbar_chat_view.dart';
import 'package:city_talks/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../cubit/chat_cubit.dart';
import '../widgets/chat_view_body.dart';

class ChatView extends StatelessWidget {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChatCubit(sl<IChatRepository>())..loadChats(),
      child: Scaffold(
        appBar: CustomAppBarChatView(title: 'Chats'),
        body: Column(
          children: [
            Expanded(child: ChatViewBody()),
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
