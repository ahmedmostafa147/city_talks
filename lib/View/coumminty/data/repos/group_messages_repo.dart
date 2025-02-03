import 'dart:developer';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/group_message_entity.dart';
import '../../domain/repo/group_repo.dart';
import '../../../../core/services/database_service/group_message_service.dart';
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
      await _groupMessageService.sendGroupMessage(
        groupId: groupMessage.groupId,
        message: groupMessageModel,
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

  @override
  Future<Either<Failure, void>> sendGroupMessage({
    required String groupId,
    required GroupMessageEntity message,
  }) async {
    try {
      final groupMessageModel = GroupMessageModel.fromEntity(message);
      await _groupMessageService.sendGroupMessage(
        groupId: groupId,
        message: groupMessageModel,
      );
      return right(null);
    } catch (e) {
      log("Error in sendGroupMessage: $e");
      return left(
          ServerFailure("An error occurred while sending group message."));
    }
  }

  @override
  Future<Either<Failure, void>> markAsDelivered(
      String messageId, String groupId) async {
    try {
      await _groupMessageService.markAsDelivered(messageId, groupId);
      return right(null);
    } catch (e) {
      log("Error in markAsDelivered: $e");
      return left(ServerFailure(
          "An error occurred while marking message as delivered."));
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead(
      String messageId, String groupId) async {
    try {
      await _groupMessageService.markAsRead(messageId, groupId);
      return right(null);
    } catch (e) {
      log("Error in markAsRead: $e");
      return left(
          ServerFailure("An error occurred while marking message as read."));
    }
  }

  @override
  Future<Either<Failure, void>> markMessagesAsRead(
      String groupId, String userId) async {
    try {
      await _groupMessageService.markMessagesAsRead(groupId, userId);
      return right(null);
    } catch (e) {
      log("Error in markMessagesAsRead: $e");
      return left(
          ServerFailure("An error occurred while marking messages as read."));
    }
  }

  @override
  Future<Either<Failure, int>> getUnreadMessagesCount(
      String groupId, String userId) async {
    try {
      final count =
          await _groupMessageService.getUnreadMessagesCount(groupId, userId);
      return right(count);
    } catch (e) {
      log("Error in getUnreadMessagesCount: $e");
      return left(ServerFailure(
          "An error occurred while getting unread messages count."));
    }
  }
}
