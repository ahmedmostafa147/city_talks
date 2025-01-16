import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../auth/data/model/auth_user_model.dart';
import '../entities/group_entity.dart';
import '../entities/group_message_entity.dart';

abstract class GroupRepo {
  Future<Either<Failure, void>> createGroup(
    GroupEntity group,
  );

  Future<Either<Failure, List<GroupEntity>>> getGroups({
    required String userId,
  });

  Future<Either<Failure, void>> addMemberToGroup({
    required GroupEntity group,
    required AuthUserModel user,
    required String role,
  });

  Future<Either<Failure, List<AuthUserModel>>> loadUsersNotInThisGroup({
    required String groupId,
  });
}

abstract class GroupMessageRepo {
  Future<Either<Failure, void>> createGroupMessage({
    required GroupMessageEntity groupMessage,
  });

  Stream<Either<Failure, List<GroupMessageEntity>>> getGroupMessages({
    required String groupId,
  });
}
