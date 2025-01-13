import 'package:city_talks/View/coumminty/domain/repo/group_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../auth/data/model/auth_user_model.dart';
import '../../../domain/entities/group_entity.dart';
import '../../../domain/entities/group_message_entity.dart';

part 'group_state.dart';

class GroupCubit extends Cubit<GroupState> {
  final GroupRepo groupRepository;
  final FirebaseAuthService firebaseAuthService;
  late final String currentUserId;
  GroupCubit(this.groupRepository, this.firebaseAuthService)
      : super(GroupInitial()) {
    currentUserId = firebaseAuthService.getCurrentUser()!.uid;
  }

  Future<void> createGroup({
    required String name,
    required String description,
    Map<String, String>? membersWithRoles,
    DateTime? createdAt,
    GroupMessageEntity? lastMessage,
    int messageCount = 0,
    bool isPublic = true,
    int maxMembers = 100,
    DateTime? lastActiveAt,
  }) async {
    emit(GroupLoading());

    try {
      final group = GroupEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        description: description,
        adminId: currentUserId,
        membersWithRoles: membersWithRoles ?? {},
        createdAt: createdAt ?? DateTime.now(),
        lastMessage: lastMessage,
        messageCount: messageCount,
        isPublic: isPublic,
        maxMembers: maxMembers,
        lastActiveAt: lastActiveAt,
      );

      await groupRepository.createGroup(group);

      emit(GroupCreated());
    } catch (e) {
      emit(GroupError('Failed to create group: $e'));
    }
  }

  Future loadUsersNotInThisGroup({
    required String groupId,
  }) async {
    emit(GroupLoading());

    try {
      final usersNotInGroup = await groupRepository.loadUsersNotInThisGroup(
        groupId: groupId,
      );

      usersNotInGroup.fold((failure) {
        emit(GroupError(failure.message));
      }, (users) {
        emit(UsersLoaded(users));
      });
    } catch (e) {
      emit(GroupError('Failed to load users not in this group: $e'));
    }
  }

  Future<void> addMemberToGroup({
    required GroupEntity group,
    required AuthUserModel user,
    required String role,
  }) async {
    emit(GroupLoading());

    try {
      await groupRepository.addMemberToGroup(
        group: group,
        user: user,
        role: role,
      );

      emit(MemberAdded());
    } catch (e) {
      emit(GroupError('Failed to add member to group: $e'));
    }
  }
}
