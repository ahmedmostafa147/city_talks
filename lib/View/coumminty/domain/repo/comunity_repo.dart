import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../auth/domain/entites/auth_user_entites.dart';
import '../../data/model/message_model.dart';
import '../entities/message_entity.dart';

abstract class ChatRepository {
  Future<Either<Failure, AuthUserEntites>> loadUser({
    required String uid,
  });

  Future<Either<Failure, List<AuthUserEntites>>> loadUsersWithoutChat({
    required String currentUserId,
  });

  Stream<Either<Failure, List<AuthUserEntites>>> streamChatUsers({
    required String uid,
  });

  Future<List<AuthUserEntites>> getCachedUsers();
}

abstract class MessageRepository {
  Future<Either<Failure, void>> sendMessage({
    required String chatId,
    required String currentUserId,
    required MessageModel message,
    required String userId2,
  });

  Stream<Either<Failure, List<MessageEntity>>> getMessages({
    required String chatId,
  });

  Future<Either<Failure, void>> updateLastMessage({
    required String currentUserId,
    required String receiverId,
    required MessageEntity message,
  });

  Future<MessageEntity?> getLastMessage({
    required String chatId,
  });

  String getChatRoomId(String currentUserId, String receiverId);

  Future<List<MessageEntity>> getInitialMessages({
    required String chatId,
  });

  Future<void> updateUnreadMessagesCount({
    required String chatId,
    required String userId,
    required MessageEntity message,
    bool increment = true,
  });

  Future<void> resetUnreadMessagesCount({
    required String chatId,
    required String userId,
  });

  Future<int> getUnreadMessagesCount(
      {required String chatId, required String uid});
}
