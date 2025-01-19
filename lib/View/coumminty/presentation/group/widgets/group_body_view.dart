import 'package:city_talks/View/coumminty/presentation/group/widgets/group_tille.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/group_entity.dart';

class GroupBodyView extends StatelessWidget {
  final List<GroupEntity> groups;
  const GroupBodyView({super.key, required this.groups});

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) {
      return const Center(child: Text("No Groups available."));
    }
    return ListView.builder(
        itemCount: groups.length,
        itemBuilder: (context, index) {
          final group = groups[index];
          return GroupTile(
            group: group,
            onTap: () {
              if (group.id.isNotEmpty) {
                GoRouter.of(context).push('/groupMessageScreen', extra: group);
              }
            },
          );
        });
  }
}
