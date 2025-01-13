import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:city_talks/View/coumminty/presentation/group/cubit/group_cubit.dart';
import 'package:city_talks/View/auth/data/model/auth_user_model.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../../injection_container.dart';
import '../../../domain/repo/group_repo.dart';

class SelectMembersScreen extends StatefulWidget {
  final String groupName;
  final String groupDescription;

  const SelectMembersScreen({
    super.key,
    required this.groupName,
    required this.groupDescription,
  });

  @override
  _SelectMembersScreenState createState() => _SelectMembersScreenState();
}

class _SelectMembersScreenState extends State<SelectMembersScreen> {
  final List<AuthUserModel> _selectedUsers = [];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GroupCubit(
        sl<GroupRepo>(),
        sl<FirebaseAuthService>(),
      )..loadUsersNotInThisGroup(groupId: ''),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('اختر الأعضاء'),
        ),
        body: BlocBuilder<GroupCubit, GroupState>(
          builder: (context, state) {
            if (state is GroupLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is UsersLoaded) {
              final users = state.users;
              return ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return Column(children: [
                    ElevatedButton(
                        child: const Text('إنشاء المجموعة'),
                        onPressed: () {
                          context.read<GroupCubit>().createGroup(
                            name: widget.groupName,
                            description: widget.groupDescription,
                            membersWithRoles: {
                              for (final user in _selectedUsers)
                                user.uId: 'member'
                            },
                          );
                        }),
                    CheckboxListTile(
                      title: Text(user.email),
                      value: _selectedUsers.contains(user),
                      onChanged: (value) {
                        setState(() {
                          if (value == true) {
                            _selectedUsers.add(user);
                          } else {
                            _selectedUsers.remove(user);
                          }
                        });
                      },
                    ),
                  ]);
                },
              );
            } else if (state is GroupError) {
              return Center(child: Text(state.message));
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}
