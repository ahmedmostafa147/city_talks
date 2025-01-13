import 'package:city_talks/View/auth/data/model/auth_user_model.dart';

import '../../../View/coumminty/data/model/group_model.dart';

abstract class GroupService {
  Future<void> createGroup({
    required GroupModel group,
    required String path,
  });
  Future<void> addMemberToGroup(
      {required GroupModel group,
      required AuthUserModel user,
      required String path,
      required String role});

  Future<List<AuthUserModel>> loadUsersNotInThisGroup({
    required String path,
    required String groupId,
  });
}
