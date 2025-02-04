import 'dart:developer';

import '../../domain/entities/chat_entity.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/backend/endpoints.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/services/database_service/chat_service.dart';
import '../../../auth/domain/entites/auth_user_entites.dart';
import '../../domain/repo/comunity_repo.dart';

class ChatRepoImpl implements IChatRepository {
  final ChatService _chatService;

  ChatRepoImpl(this._chatService);

  @override
  Future<Either<Failure, AuthUserEntites>> loadUser({
    required String uid,
  }) async {
    try {
      final user = await _chatService.loadUser(
        path: EndPoints.users,
        uid: uid,
      );

      return right(user);
    } on CustomException catch (e) {
      log("CustomException in loadUser: ${e.message}");
      return left(ServerFailure("An error occurred while loading user."));
    } catch (e) {
      log("Unexpected error in loadUser: $e");
      return left(ServerFailure("An unexpected error occurred."));
    }
  }

  @override
  Future<Either<Failure, List<AuthUserEntites>>> loadUsersWithoutChat({
    required String currentUserId,
  }) async {
    try {
      final result = await _chatService.loadAvailableUsers(
        path: EndPoints.users,
        currentUserId: currentUserId,
      );

      return right(result);
    } catch (e, stackTrace) {
      log("Error in loadUsersWithoutChat: $e", stackTrace: stackTrace);
      return left(ServerFailure("Failed to load users without chat: $e"));
    }
  }

  @override
  Stream<Either<Failure, List<ChatEntity>>> streamChatUsers({
    required String uid,
  }) async* {
    try {
      final usersStream = _chatService.getChats(
        uid: uid,
        chatPath: EndPoints.chats,
        userPath: EndPoints.users,
      );

      await for (final chats in usersStream) {
        try {
          yield Right(chats);
        } catch (e) {
          log('Error processing chat data: $e');
          yield Left(ServerFailure('Error processing chat data'));
        }
      }
    } catch (e, stackTrace) {
      log("Error in streamChatUsers: $e", stackTrace: stackTrace);
      yield Left(ServerFailure("Error in streaming chat users. Details: $e"));
    }
  }
}
