import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../View/coumminty/data/model/message_model.dart';

import '../../../View/coumminty/domain/entities/message_entity.dart';

abstract class MessageService {
  Future<void> sendMessage({
    required String chatId,
    required String currentUserId,
    required MessageModel message,
    required String userId2,
    required String chatPath,
    required String messagePath,
  });

  Stream<List<MessageEntity>> streamMessages({
    required String chatId,
    required String chatPath,
    required String messagePath,
    int? limit,
    DocumentSnapshot? startAfterDocument,
    bool descending = true,
  });

  Future<void> updateLastMessage({
    required String chatId,
    required String chatPath,
    required MessageEntity message,
  });

  Future<MessageEntity?> getLastMessage({
    required String chatId,
    required String chatPath,
  });
  Future<List<MessageEntity>> getInitialMessages({
    required String chatId,
    required String chatPath,
    required String messagePath,
    required DocumentSnapshot? startAfterDocument,
  });

  Future<void> updateUnreadMessagesCount({
    required String chatId,
    required String userId,
    required String chatPath,
    required MessageEntity message, // استخدام MessageEntity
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
