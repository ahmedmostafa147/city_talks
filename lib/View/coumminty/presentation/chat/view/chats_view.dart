import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../../injection_container.dart';
import '../../../domain/repo/comunity_repo.dart';
import '../../widgets/chat_tile.dart';
import '../cubit/chats_cubit.dart';

class ChatsView extends StatelessWidget {
  const ChatsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChatCubit(
        chatRepository: sl<ChatRepository>(),
        firebaseAuthService: sl<FirebaseAuthService>(),
      )..streamChatUsers(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Chats"),
        ),
        body: BlocBuilder<ChatCubit, ChatState>(
          builder: (context, state) {
            if (state is ChatUsersLoaded) {
              final chat = state.chat;
              if (chat.isEmpty) {
                return const Center(child: Text("No chats available."));
              }

              return ListView.builder(
                itemCount: chat.length,
                itemBuilder: (context, index) {
                  final chatEntity = chat[index];
                  final user = context.read<ChatCubit>().cachedChatUsers[index];

                  return ChatTile(
                    user: user,
                    chatEntity: chatEntity,
                    onTap: () {
                      context.push('/messagesView', extra: {
                        'user': user,
                        'chatEntity': chatEntity,
                      });
                    },
                  );
                },
              );
            } else if (state is ChatUsersError) {
              return Center(child: Text(state.errorMessage));
            } else {
              return const Center(child: CircularProgressIndicator());
            }
          },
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
