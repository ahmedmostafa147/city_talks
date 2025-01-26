import 'dart:async';

import '../../../domain/repo/group_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../auth/data/model/auth_user_model.dart';
import '../../../domain/entities/group_entity.dart';
import '../../../domain/entities/group_message_entity.dart';
import 'package:meta/meta.dart';

part 'group_state.dart';

class GroupCubit extends Cubit<GroupState> {
  final IGroupRepository iGroupRepository;
  final FirebaseAuthService firebaseAuthService;
  late final String currentUserId;
  StreamSubscription? _groupStreamSubscription;
  bool _isClosed = false;

  GroupCubit(this.iGroupRepository, this.firebaseAuthService)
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
        createdAt: createdAt ?? DateTime.now(), // استخدام DateTime.now()
        membersWithRoles: membersWithRoles ?? {},
        lastMessage: lastMessage,
        isPublic: isPublic,
        maxMembers: maxMembers,
      );

      final result = await iGroupRepository.createGroup(group);

      result.fold(
        (failure) {
          emit(GroupError('Failed to create group: ${failure.message}'));
        },
        (groupId) {
          emit(GroupCreated(groupId)); // إرجاع groupId
        },
      );
    } catch (e) {
      emit(GroupError('Failed to create group: $e'));
    }
  }

  Future<void> loadGroups() async {
    if (_isClosed) return;
    emit(GroupLoading());
    _groupStreamSubscription?.cancel();

    try {
      final groups = await iGroupRepository.getGroups(userId: currentUserId);

      groups.fold((failure) {
        emit(GroupError(failure.message));
      }, (groups) {
        emit(GroupsLoaded(groups));
      });
    } catch (e) {
      emit(GroupError('Failed to load groups: $e'));
    }
  }

  Future loadUsersNotInThisGroup({
    required String groupId,
  }) async {
    emit(GroupLoading());

    try {
      _groupStreamSubscription?.cancel();

      final usersNotInGroup = await iGroupRepository.loadUsersNotInThisGroup(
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
      await iGroupRepository.addMemberToGroup(
        group: group,
        user: user,
        role: role,
      );

      emit(MemberAdded());
    } catch (e) {
      emit(GroupError('Failed to add member to group: $e'));
    }
  }

  @override
  Future<void> close() {
    _isClosed = true;
    _groupStreamSubscription?.cancel();
    return super.close();
  }
}
