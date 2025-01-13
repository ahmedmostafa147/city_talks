import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../auth/data/model/auth_user_model.dart';
import '../entities/group_entity.dart';

abstract class GroupRepo {
  Future<Either<Failure, void>> createGroup(
    GroupEntity group,
  );

  Future<Either<Failure, void>> addMemberToGroup({
    required GroupEntity group,
    required AuthUserModel user,
    required String role,
  });

  Future<Either<Failure, List<AuthUserModel>>> loadUsersNotInThisGroup({
    required String groupId,
  });
}

abstract class GroupMessageRepo {}
