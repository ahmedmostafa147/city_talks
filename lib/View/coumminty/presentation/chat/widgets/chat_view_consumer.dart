import 'package:city_talks/View/coumminty/presentation/chat/cubit/chats_cubit.dart';
import 'package:city_talks/View/coumminty/presentation/chat/widgets/chat_view_body.dart';
import 'package:city_talks/widget/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../widget/failure_snack_bar.dart';
import '../../../../../widget/progress_hub_wrapper.dart';

class ChatViewConsumer extends StatelessWidget {
  const ChatViewConsumer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChatCubit, ChatState>(
      listener: (context, state) {
        if (state is ChatUsersError) {
          ScaffoldMessenger.of(context).showSnackBar(
            FailureSnackBar(
                context: context,
                title: "Failure",
                message: state.errorMessage),
          );
        }
      },
      builder: (context, state) {
        if (state is ChatUsersLoaded) {
          return ProgressHUDWrapper(
            inAsyncCall: state is LoadingChatUsers,
            child: ChatViewBody(
                chat: state.chat,
                users: context.read<ChatCubit>().cachedChatUsers),
          );
        } else {
          return const Center(child: LoadingWidget());
        }
      },
    );
  }
}
