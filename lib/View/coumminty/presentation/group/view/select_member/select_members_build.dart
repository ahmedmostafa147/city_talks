import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../../Core/theme/app_colors.dart';
import '../../../../../auth/data/model/auth_user_model.dart';
import '../../group_cubit/group_cubit.dart';
import 'select_member_widgets.dart';

class SelectMembersBuild extends StatefulWidget {
  final String groupName;
  final String groupDescription;

  const SelectMembersBuild({
    super.key,
    required this.groupName,
    required this.groupDescription,
  });

  @override
  _SelectMembersBuildState createState() => _SelectMembersBuildState();
}

class _SelectMembersBuildState extends State<SelectMembersBuild> {
  final List<AuthUserModel> _selectedUsers = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Members"),
      ),
      body: BlocBuilder<GroupCubit, GroupState>(
        builder: (context, state) {
          if (state is GroupLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is UsersLoaded) {
            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: state.users.length,
                    itemBuilder: (context, index) {
                      final user = state.users[index];
                      return UserTile(
                        user: user,
                        isSelected: _selectedUsers.contains(user),
                        onSelected: (isSelected) {
                          setState(() {
                            if (isSelected) {
                              _selectedUsers.add(user);
                            } else {
                              _selectedUsers.remove(user);
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
                if (_selectedUsers.isNotEmpty)
                  CreateGroupButton(
                    onPressed: () async {
                      final groupCubit = context.read<GroupCubit>();

                      groupCubit.createGroup(
                        name: widget.groupName,
                        description: widget.groupDescription,
                        membersWithRoles: {
                          for (final user in _selectedUsers) user.uId: 'member'
                        },
                      );

                      groupCubit.stream.listen((state) {
                        if (state is GroupCreated) {
                          GoRouter.of(context)
                              .push('/groupMessageView', extra: state.group);
                        } else if (state is GroupError) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(state.message)),
                          );
                        }
                      });
                    },
                  ),
              ],
            );
          } else if (state is GroupError) {
            return Center(
              child: Text(
                state.message,
                style: const TextStyle(color: AppColors.error),
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
