import 'package:city_talks/View/coumminty/domain/repo/group_repo.dart';
import 'package:city_talks/View/coumminty/presentation/group/widgets/group_view_consumer.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../chat/widgets/custom_appbar_chat_view.dart';
import '../group_cubit/group_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../injection_container.dart';

class GroupView extends StatelessWidget {
  const GroupView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (context) => GroupCubit(
              sl<IGroupRepository>(),
              sl<FirebaseAuthService>(),
            )..loadGroups(),
        child: Scaffold(
          appBar: CustomAppBarChatView(title: 'Groups'),
          body: Column(
            children: [
              Expanded(child: GroupViewConsumer()),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            heroTag: "btn1",
            onPressed: () {
              GoRouter.of(context).push('/createGroupScreen');
            },
            child: const Icon(Icons.group_add),
          ),
        ));
  }
}
