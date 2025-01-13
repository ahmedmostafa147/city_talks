import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/backend/endpoints.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/services/database_service/chat_service.dart';
import '../../../auth/data/model/auth_user_model.dart';
import '../../../auth/domain/entites/auth_user_entites.dart';
import '../../domain/repo/comunity_repo.dart';

class ChatRepoImpl extends ChatRepository {
  final ChatService _chatService;
  final SharedPreferences _prefs;

  ChatRepoImpl(this._chatService, this._prefs);

  Future<void> _cacheUsers(List<AuthUserEntites> users) async {
    final userJsonList = users.map((user) => user.toJson()).toList();
    await _prefs.setString('cached_users', jsonEncode(userJsonList));
  }

  @override
  Future<List<AuthUserEntites>> getCachedUsers() async {
    final cachedUsers = _prefs.getString('cached_users');
    if (cachedUsers != null) {
      final userJsonList = jsonDecode(cachedUsers) as List<dynamic>;
      return userJsonList.map((json) => AuthUserModel.fromJson(json)).toList();
    }
    return [];
  }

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
  Stream<Either<Failure, List<AuthUserEntites>>> streamChatUsers({
    required String uid,
  }) async* {
    try {
      final cachedUsers = await getCachedUsers();
      if (cachedUsers.isNotEmpty) {
        yield right(cachedUsers);
      }

      final usersStream = _chatService.streamChatUsers(
        uid: uid,
        chatPath: EndPoints.chats,
        userPath: EndPoints.users,
      );

      yield* usersStream.map(
        (users) {
          _cacheUsers(users);
          return Right(users);
        },
      );
    } catch (e, stackTrace) {
      log("Error in streamChatUsers: $e", stackTrace: stackTrace);
      yield Left(ServerFailure("Error in streaming chat users. Details: $e"));
    }
  }
}
