import '../../../View/coumminty/data/model/message_model.dart';

import '../../../View/coumminty/domain/entities/message_entity.dart';

abstract class MessageService {
  Future<void> sendMessage({
    required String chatId,
    required MessageModel message,
    required String chatPath,
    required String messagePath,
  });

  Stream<List<MessageEntity>> streamMessages({
    required String chatId,
    required String chatPath,
    required String messagePath,
    int? limit,
    DateTime? startAfter,
    bool descending = true,
  });

  Future<void> updateLastMessage({
    required String chatId,
    required String currentUserId,
    required String receiverId,
    required String chatPath,
    required String message,
    required DateTime timestamp,
  });

  Future<Map<String, dynamic>?> getLastMessage({
    required String chatId,
    required String chatPath,
  });
  Future<List<MessageEntity>> getInitialMessages({
    required String chatId,
    required String chatPath,
    required String messagePath,
  });
  Future<void> updateUnreadMessagesCount({
    required String chatId,
    required String userId,
    required String chatPath,
    bool increment = true,
  });
  Future<void> resetUnreadMessagesCount({
    required String chatId,
    required String userId,
    required String chatPath,
  });

  Stream<Map<String, bool>> streamTypingStatus({
    required String chatId,
    required String chatPath,
  });

  Stream<Map<String, bool>> streamOnlineStatus({
    required String chatId,
    required String chatPath,
  });
  Future<int> getUnreadMessagesCount(
      {required String chatId, required String chatPath, required String uid});
}
