import 'package:city_talks/View/coumminty/domain/repo/group_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/services/firebase_auth_service.dart';
import '../../../../../../injection_container.dart';
import '../../../../domain/entities/group_entity.dart';
import '../message_group_cubit/group_messages_cubit.dart';
import 'group_message_view_body.dart';

class GroupMessageView extends StatelessWidget {
  final GroupEntity groupEntity;

  const GroupMessageView({super.key, required this.groupEntity});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GroupMessagesCubit(
        iGroupMessagesRepository: sl<IGroupMessageRepository>(),
        firebaseAuthService: sl<FirebaseAuthService>(),
      )..getGroupMessages(groupEntity.id),
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              CircleAvatar(
                backgroundImage: groupEntity.imageUrl != null
                    ? NetworkImage(groupEntity.imageUrl!)
                    : null,
                child: groupEntity.imageUrl == null
                    ? Text(groupEntity.name[0].toUpperCase())
                    : null,
              ),
              const SizedBox(width: 10),
              Text(groupEntity.name),
            ],
          ),
        ),
        body: GroupMessageViewBody(groupEntity: groupEntity),
      ),
    );
  }
}
