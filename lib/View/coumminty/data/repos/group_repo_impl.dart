import 'dart:developer';

import '../../../auth/data/model/auth_user_model.dart';
import '../../../../core/backend/endpoints.dart';
import '../../../../core/services/database_service/group_service.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/group_entity.dart';
import '../../domain/repo/group_repo.dart';
import '../model/group_model.dart';

class GroupRepositoryImpl implements IGroupRepository {
  final GroupService _groupService;

  GroupRepositoryImpl(this._groupService);

  @override
  Future<Either<Failure, GroupEntity>> createGroup(GroupEntity group) async {
    try {
      GroupModel groupModel = GroupModel.fromEntity(group);
      await _groupService.createGroup(
          group: groupModel, path: EndPoints.groups);
      return right(group); // إرجاع id الجروب
    } catch (e) {
      log("Error in createGroup: $e");
      return left(ServerFailure("An error occurred while creating group."));
    }
  }

  @override
  Future<Either<Failure, List<GroupEntity>>> getGroups({
    required String userId,
  }) async {
    try {
      List<GroupModel> groups = await _groupService.getGroups(
        path: EndPoints.groups,
        userId: userId,
      );

      return right(groups.toList());
    } catch (e) {
      log("Error in getGroups: $e");
      return left(ServerFailure("An error occurred while getting groups. "));
    }
  }

  @override
  Future<Either<Failure, void>> addMemberToGroup({
    required GroupEntity group,
    required AuthUserModel user,
    required String role,
  }) async {
    try {
      await _groupService.addMemberToGroup(
        group: GroupModel.fromEntity(group),
        path: EndPoints.groups,
        user: user,
        role: role,
      );
      return right(null);
    } catch (e) {
      log("Error in addMemberToGroup: $e");
      return left(
          ServerFailure("An error occurred while adding member to group. "));
    }
  }

  @override
  Future<Either<Failure, List<AuthUserModel>>> loadUsersNotInThisGroup({
    required String groupId,
  }) async {
    try {
      List<AuthUserModel> usersNotInGroup = await _groupService
          .loadUsersNotInThisGroup(path: EndPoints.users, groupId: groupId);

      return right(usersNotInGroup);
    } catch (e) {
      log("Error in loadUsersNotInThisGroup: $e");
      return left(ServerFailure(
          "An error occurred while loading users not in this group. "));
    }
  }
}
