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
        sl<MessageRepository>(),
        sl<ChatRepository>(),
        sl<FirebaseAuthService>(),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Chats"),
        ),
        body: BlocBuilder<ChatCubit, ChatState>(
          builder: (context, state) {
            if (state is ChatUsersLoaded) {
              final chatUsers = state.users;
              if (chatUsers.isEmpty) {
                return const Center(child: Text("No chats available."));
              }

              return ListView.builder(
                itemCount: chatUsers.length,
                itemBuilder: (context, index) {
                  final user = chatUsers[index];
                  return ChatTile(
                    user: user,
                    onTap: () {
                      context.push('/messagesView', extra: user);
                    },
                  );
                },
              );
            } else if (state is ChatUsersError) {
              return Center(child: Text(state.errorMessage));
            } else {
              // نعرض البيانات المخزنة مؤقتًا إذا كانت موجودة
              final cubit = context.read<ChatCubit>();
              if (cubit.cachedChatUsers.isNotEmpty) {
                return ListView.builder(
                  itemCount: cubit.cachedChatUsers.length,
                  itemBuilder: (context, index) {
                    final user = cubit.cachedChatUsers[index];
                    return ChatTile(
                      user: user,
                      onTap: () {
                        context.push('/messagesView', extra: user);
                      },
                    );
                  },
                );
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            }
          },
        ),
      ),
    );
  }
}
