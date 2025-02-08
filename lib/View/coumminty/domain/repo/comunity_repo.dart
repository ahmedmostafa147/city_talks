import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../auth/domain/entites/auth_user_entites.dart';
import '../../data/model/chat_with_other_user.dart';
import '../entities/chat_entity.dart';
import '../entities/message_entity.dart';

abstract class IChatRepository {
  /// Loads a user by their UID.
  Future<Either<Failure, AuthUserEntites>> loadUser({
    required String uid,
  });

  /// Loads users who do not have a chat with the current user.
  Future<Either<Failure, List<AuthUserEntites>>> loadUsersWithoutChat({
    required String currentUserId,
  });

  Future<Either<Failure, List<ChatWithOtherUser>>> getChatsWithOtherUsers({
    required String uid,
  });
}

abstract class IMessageRepository {
  /// Sends a message in a chat.
  Future<Either<Failure, void>> sendMessage({
    required ChatEntity chat,
    required MessageEntity message,
  });

  /// Streams the list of messages for a specific chat.
  Stream<Either<Failure, List<MessageEntity>>> getMessages({
    required ChatEntity chat,
  });

  Future<Either<Failure, void>> markAsDelivered(String messageId);

  Future<Either<Failure, void>> markAsRead(String messageId);
  Future<Either<Failure, int>> getUnreadMessagesCount(
      String chatId, String userId);
  Future<Either<Failure, void>> markMessagesAsRead(
      String chatId, String userId);
}
