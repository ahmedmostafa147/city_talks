import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../auth/domain/entites/auth_user_entites.dart';

class UserListTile extends StatelessWidget {
  final AuthUserEntites user;

  const UserListTile({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        child: user.imageUrl != null
            ? Image.network(user.imageUrl!)
            : Text(user.name[0].toUpperCase()),
      ),
      title: Text(user.name),
      subtitle: Text(user.email),
      onTap: () {
        context.push('/messagesView', extra: user);
      },
    );
  }
}