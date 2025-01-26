part of 'group_cubit.dart';

@immutable
abstract class GroupState {}

class GroupInitial extends GroupState {}

class GroupLoading extends GroupState {}

class GroupCreated extends GroupState {
  final GroupEntity group; // إضافة groupId
  GroupCreated(this.group);
}

class UsersLoaded extends GroupState {
  final List<AuthUserModel> users;
  UsersLoaded(this.users);
}

class GroupsLoaded extends GroupState {
  final List<GroupEntity> groups;
  GroupsLoaded(this.groups);
}

class MemberAdded extends GroupState {}

class GroupError extends GroupState {
  final String message;
  GroupError(this.message);
}
