import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../injection_container.dart';
import '../../../../auth/domain/entites/auth_user_entites.dart';
import '../../widgets/chat_tile.dart';
import '../cubit/chats_cubit.dart';

class ChatsView extends StatelessWidget {
  const ChatsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ChatCubit>()..streamChatUsers(),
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
                  final otherUserId = chatEntity.participants.firstWhere(
                    (element) =>
                        element != context.read<ChatCubit>().currentUserId,
                  );

                  return FutureBuilder<AuthUserEntites>(
                    future: sl<ChatCubit>().loadUser(otherUserId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return CircularProgressIndicator();
                      }

                      if (snapshot.hasError) {
                        return Text('Error: ${snapshot.error}');
                      }

                      final user = snapshot.data!;

                      return ChatTile(
                        user: user,
                        onTap: () {
                          final user = snapshot.data!;

                          context.push('/messagesView', extra: {
                            'user': user,
                            'chatEntity': chatEntity,
                          });
                        },
                      );
                    },
                  );
                },
              );
            } else if (state is ChatUsersError) {
              return Center(child: Text(state.errorMessage));
            } else {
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
