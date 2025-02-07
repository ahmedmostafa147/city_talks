import 'dart:developer';

import '../../domain/entities/chat_entity.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/backend/endpoints.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/services/database_service/chat_service.dart';
import '../../../auth/domain/entites/auth_user_entites.dart';
import '../../domain/repo/comunity_repo.dart';
import '../model/chat_model.dart';
import '../source/chat_local_data_source.dart';

class ChatRepoImpl implements IChatRepository {
  final ChatService _chatService;
  final ChatLocalDataSource _localDataSource;

  ChatRepoImpl(this._chatService, this._localDataSource);

  @override
  Future<Either<Failure, AuthUserEntites>> loadUser({
    required String uid,
  }) async {
    try {
      final user = await _chatService.loadUser(path: EndPoints.users, uid: uid);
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
      final localChats = await _localDataSource.getPaginatedChats().first;
      if (localChats.isNotEmpty) {
        yield Right(localChats.map((chat) => chat.toEntity()).toList());
      }

      final remoteStream =
          _chatService.getChats(uid: uid, chatPath: EndPoints.chats);
      await for (final remoteChats in remoteStream) {
        final localChatIds = localChats.map((chat) => chat.chatId).toSet();
        final remoteChatIds = remoteChats.map((chat) => chat.chatId).toSet();

        final newChats =
            remoteChats.where((chat) => !localChatIds.contains(chat.chatId));
        final updatedChats =
            remoteChats.where((chat) => localChatIds.contains(chat.chatId));

        // حفظ المحادثات الجديدة
        await Future.wait(newChats.map(
            (chat) => _localDataSource.saveChat(ChatModel.fromEntity(chat))));

        // تحديث المحادثات الموجودة
        for (final chat in updatedChats) {
          await _localDataSource.updateLastMessage(
              chat.chatId, chat.lastMessage!);
        }

        yield Right(remoteChats);
      }
    } catch (e, stackTrace) {
      log("Error: $e", stackTrace: stackTrace);
      yield Left(ServerFailure(e.toString()));
    }
  }
}
