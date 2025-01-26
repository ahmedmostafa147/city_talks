import 'dart:developer';
import '../../domain/repo/group_repo.dart';
import '../../../../core/services/database_service/group_message_service.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/group_message_entity.dart';
import '../model/group_message_model.dart';

class GroupMessagesRepoImpl implements IGroupMessageRepository {
  final GroupMessageService _groupMessageService;

  GroupMessagesRepoImpl(this._groupMessageService);

  @override
  Future<Either<Failure, void>> createGroupMessage({
    required GroupMessageEntity groupMessage,
  }) async {
    try {
      final groupMessageModel = GroupMessageModel.fromEntity(groupMessage);
      await _groupMessageService.createGroupMessage(
        groupMessage: groupMessageModel,
      );
      return right(null);
    } catch (e) {
      log("Error in createGroupMessage: $e");
      return left(
          ServerFailure("An error occurred while creating group message."));
    }
  }

  @override
  Stream<Either<Failure, List<GroupMessageEntity>>> getGroupMessages({
    required String groupId,
  }) async* {
    try {
      final groupMessages = _groupMessageService.getGroupMessages(
        groupId: groupId,
      );
      yield* groupMessages.map(
        (messages) => right(
          messages.map((e) => e.toEntity()).toList(),
        ),
      );

      log('GroupMessages retrieved successfully from repo $groupMessages');
    } catch (e) {
      log("Error in getGroupMessages: $e");
      yield left(
          ServerFailure("An error occurred while getting group messages."));
    }
  }
}
