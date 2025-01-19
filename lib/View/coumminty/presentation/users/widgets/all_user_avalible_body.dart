import 'package:city_talks/View/coumminty/presentation/users/widgets/user_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../../injection_container.dart';
import '../../../../auth/domain/entites/auth_user_entites.dart';

class AllUserAvailableBody extends StatelessWidget {
  final List<AuthUserEntites> users;
  const AllUserAvailableBody({super.key, required this.users});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: users.length,
      itemBuilder: (context, index) {
        final AuthUserEntites user = users[index];
        return UserListTile(user: user); // استخدام UserListTile
      },
    );
  }
}
