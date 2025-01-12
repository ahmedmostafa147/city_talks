import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../../injection_container.dart';
import '../../../data/repos/chat_repo_impl.dart';
import '../../../data/repos/message_repo_impl.dart';
import '../../widgets/chat_tile.dart';
import '../../widgets/search_field.dart';
import '../cubit/chats_cubit.dart';

class ChatsView extends StatelessWidget {
  const ChatsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChatCubit(
        sl<MessageRepoImpl>(),
        sl<ChatRepoImpl>(),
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
                  return Column(
                    children: [
                      SearchField(),
                      SizedBox(height: 10),
                      ChatTile(
                        user: user,
                        onTap: () {
                          context.push('/messagesView', extra: user);
                        },
                      ),
                    ],
                  );
                },
              );
            } else if (state is ChatUsersError) {
              return Center(child: Text(state.errorMessage));
            } else {
              return const Center(child: Text("No chats available."));
            }
          },
        ),
      ),
    );
  }
}
