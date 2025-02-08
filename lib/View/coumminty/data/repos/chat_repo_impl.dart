import 'dart:developer';
import 'package:dartz/dartz.dart';
import '../../../../core/backend/endpoints.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/services/database_service/chat_service.dart';
import '../../../auth/domain/entites/auth_user_entites.dart';
import '../../domain/entities/chat_entity.dart';
import '../../domain/repo/comunity_repo.dart';
import '../model/chat_model.dart';
import '../model/chat_with_other_user.dart';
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
  Future<Either<Failure, List<ChatWithOtherUser>>> getChatsWithOtherUsers({
    required String uid,
  }) async {
    try {
      // 1. جلب المحادثات المخزنة محلياً
      final localChatsSnapshot =
          await _localDataSource.getPaginatedChats().first;
      final List<ChatEntity> localChats =
          localChatsSnapshot.map((chatModel) => chatModel.toEntity()).toList();

      // تحويل المحادثات المحلية لكائنات ChatWithOtherUser
      final localCombinedChats = await Future.wait(localChats.map((chat) async {
        final otherUserId = chat.participants.firstWhere(
          (id) => id != uid,
          orElse: () => '',
        );
        if (otherUserId.isEmpty) {
          return ChatWithOtherUser(chat: chat, otherUser: null);
        }
        final userResult = await loadUser(uid: otherUserId);
        return userResult.fold(
          (failure) => ChatWithOtherUser(chat: chat, otherUser: null),
          (otherUser) => ChatWithOtherUser(chat: chat, otherUser: otherUser),
        );
      }));

      // 2. جلب المحادثات من السيرفر
      final remoteChatsStream =
          _chatService.getChats(uid: uid, chatPath: EndPoints.chats);
      final remoteChatsSnapshot = await remoteChatsStream.first;
      final List<ChatEntity> remoteChats =
          remoteChatsSnapshot.map((chatModel) => chatModel.toEntity()).toList();

      // 3. حفظ المحادثات الجديدة والمحدثة في التخزين المحلي
      for (final chat in remoteChats) {
        await _localDataSource.saveChat(ChatModel.fromEntity(chat));
      }

      // 4. تحويل بيانات المحادثات من السيرفر لكائنات ChatWithOtherUser
      final remoteCombinedChats =
          await Future.wait(remoteChats.map((chat) async {
        final otherUserId = chat.participants.firstWhere(
          (id) => id != uid,
          orElse: () => '',
        );
        if (otherUserId.isEmpty) {
          return ChatWithOtherUser(chat: chat, otherUser: null);
        }
        final userResult = await loadUser(uid: otherUserId);
        return userResult.fold(
          (failure) => ChatWithOtherUser(chat: chat, otherUser: null),
          (otherUser) => ChatWithOtherUser(chat: chat, otherUser: otherUser),
        );
      }));

      // 5. لو المحادثات من السيرفر موجودة بنستخدمها، وإلا نرجع بيانات الكاش المحلي
      if (remoteCombinedChats.isNotEmpty) {
        return right(remoteCombinedChats);
      } else {
        return right(localCombinedChats);
      }
    } catch (e, stackTrace) {
      log("Error in getChatsWithOtherUsers: $e", stackTrace: stackTrace);
      return left(ServerFailure("Failed to load chats with other users: $e"));
    }
  }

  @override
  Future<Either<Failure, List<AuthUserEntites>>> loadUsersWithoutChat({
    required String currentUserId,
  }) async {
    try {
      final result = await _chatService.loadAvailableUsers(
        usersCollectionPath: EndPoints.users,
        chatsCollectionPath: EndPoints.chats,
        currentUserId: currentUserId,
      );
      return right(result);
    } catch (e, stackTrace) {
      log("Error in loadUsersWithoutChat: $e", stackTrace: stackTrace);
      return left(ServerFailure("Failed to load users without chat: $e"));
    }
  }
}
