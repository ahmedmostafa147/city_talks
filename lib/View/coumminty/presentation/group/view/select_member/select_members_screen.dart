import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../group_cubit/group_cubit.dart';
import '../../../../../../core/services/firebase_auth_service.dart';
import '../../../../../../injection_container.dart';
import '../../../../domain/repo/group_repo.dart';
import 'select_members_build.dart';

class SelectMembersScreen extends StatelessWidget {
  final String groupName;
  final String groupDescription;

  const SelectMembersScreen({
    super.key,
    required this.groupName,
    required this.groupDescription,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GroupCubit(
        sl<IGroupRepository>(),
        sl<FirebaseAuthService>(),
      )..loadUsersNotInThisGroup(groupId: ''),
      child: SelectMembersBuild(
        groupName: groupName,
        groupDescription: groupDescription,
      ),
    );
  }
}
