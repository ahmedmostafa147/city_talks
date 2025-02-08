import 'package:city_talks/View/coumminty/presentation/chat/cubit/chat_state.dart';
import 'package:city_talks/View/coumminty/presentation/chat/widgets/chat_tille_card.dart';
import 'package:city_talks/core/services/firebase_auth_service.dart';
import 'package:city_talks/widget/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../injection_container.dart';
import '../../../data/source/message_local_data_source.dart';
import '../../../domain/repo/comunity_repo.dart';
import '../cubit/chat_cubit.dart';
import '../messages/cubit/messages_cubit.dart';

class ChatViewBody extends StatelessWidget {
  const ChatViewBody({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        if (state is ChatLoading) {
          return const Center(child: LoadingWidget());
        } else if (state is ChatLoaded) {
          if (state.chats.isEmpty) {
            return const Center(child: Text("No Chats yet."));
          }
          return BlocProvider(
            create: (context) => MessagesCubit(
              iMessageRepository: sl<IMessageRepository>(),
              firebaseAuthService: sl<FirebaseAuthService>(),
              localDataSource: sl<MessageLocalDataSource>(),
            ),
            child: ListView.builder(
                itemCount: state.chats.length,
                itemBuilder: (context, index) {
                  final chatWithOtherUser = state.chats[index];

                  return ChatTile(
                    chat: chatWithOtherUser.chat,
                    user: chatWithOtherUser.otherUser!,
                    onTap: () {
                      context.push('/messagesView', extra: {
                        'user': chatWithOtherUser.otherUser,
                        'chatEntity': chatWithOtherUser.chat,
                      });
                    },
                  );
                }),
          );
        }
        return Container();
      },
    );
  }
}
