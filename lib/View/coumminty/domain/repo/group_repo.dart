import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../auth/data/model/auth_user_model.dart';
import '../entities/group_entity.dart';
import '../entities/group_message_entity.dart';

abstract class IGroupRepository {
  /// Creates a new group.
  Future<Either<Failure, GroupEntity>> createGroup(
    GroupEntity group,
  );

  /// Retrieves the list of groups for a specific user.
  Future<Either<Failure, List<GroupEntity>>> getGroups({
    required String userId,
  });

  /// Adds a member to a group with a specific role.
  Future<Either<Failure, void>> addMemberToGroup({
    required GroupEntity group,
    required AuthUserModel user,
    required String role,
  });

  /// Loads users who are not members of a specific group.
  Future<Either<Failure, List<AuthUserModel>>> loadUsersNotInThisGroup({
    required String groupId,
  });
}

abstract class IGroupMessageRepository {
  /// Creates a new group message.
  Future<Either<Failure, void>> createGroupMessage({
    required GroupMessageEntity groupMessage,
  });

  /// Streams the list of messages for a specific group.
  Stream<Either<Failure, List<GroupMessageEntity>>> getGroupMessages({
    required String groupId,
  });
  Future<Either<Failure, void>> sendGroupMessage({
    required String groupId,
    required GroupMessageEntity message,
  });

  Future<Either<Failure, void>> markAsDelivered(
      String messageId, String groupId);

  Future<Either<Failure, void>> markAsRead(String messageId, String groupId);

  Future<Either<Failure, void>> markMessagesAsRead(
      String groupId, String userId);

  Future<Either<Failure, int>> getUnreadMessagesCount(
      String groupId, String userId);
}
