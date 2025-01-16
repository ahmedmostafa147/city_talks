import 'dart:developer';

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
        create: (context) => sl<GroupCubit>()..loadGroups(),
        child: Scaffold(
          appBar: AppBar(
            title: const Text("Groups"),
          ),
          body: BlocBuilder<GroupCubit, GroupState>(
            builder: (context, state) {
              if (state is GroupLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is GroupError) {
                return Center(
                  child: Text(
                    "Error: ${state.message}",
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.red,
                    ),
                  ),
                );
              } else if (state is GroupsLoaded) {
                final groups = state.groups;
                if (groups.isEmpty) {
                  return const Center(
                    child: Text(
                      "No groups available",
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: groups.length,
                  itemBuilder: (context, index) {
                    final group = groups[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(group.name[0].toUpperCase()),
                      ),
                      title: Text(group.name),
                      subtitle: Text(group.description),
                      onTap: () {
                        if (group.id.isNotEmpty) {
                          GoRouter.of(context)
                              .push('/groupMessageScreen', extra: group);
                        } else {
                          log('Group ID is empty');
                        }
                      },
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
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
