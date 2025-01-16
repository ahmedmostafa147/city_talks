import 'dart:convert';
import 'dart:developer';

import 'package:city_talks/View/coumminty/data/model/chat_model.dart';
import 'package:city_talks/View/coumminty/domain/entities/chat_entity.dart';
import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/backend/endpoints.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/services/database_service/chat_service.dart';
import '../../../auth/domain/entites/auth_user_entites.dart';
import '../../domain/repo/comunity_repo.dart';

class ChatRepoImpl extends ChatRepository {
  final ChatService _chatService;

  ChatRepoImpl(
    this._chatService,
  );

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
      log("Error in loadUser: $e");
      return left(ServerFailure("An error occurred while loading user."));
    }
  }

  @override
  Future<Either<Failure, List<AuthUserEntites>>> loadUsersWithoutChat({
    required String currentUserId,
  }) async {
    try {
      final result = await _chatService.loadUsersWithoutChat(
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
      final usersStream = _chatService.streamUserChats(
        uid: uid,
        chatPath: EndPoints.chats,
        userPath: EndPoints.users,
      );

      yield* usersStream.map(
        (users) {
          return Right(users);
        },
      );
    } catch (e, stackTrace) {
      log("Error in streamChatUsers: $e", stackTrace: stackTrace);
      yield Left(ServerFailure("Error in streaming chat users. Details: $e"));
    }
  }
}
