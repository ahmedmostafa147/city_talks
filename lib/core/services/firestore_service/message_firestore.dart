import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../View/coumminty/data/model/message_model.dart';
import '../../../View/coumminty/domain/entities/message_entity.dart';
import '../database_service/message_service.dart';

class MessageFirestore implements MessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance
    ..settings = const Settings(persistenceEnabled: true);

  @override
  Future<void> sendMessage({
    required String chatId,
    required String currentUserId,
    required MessageModel message,
    required String userId2,
    required String chatPath,
    required String messagePath,
  }) async {
    try {
      await _firestore
          .collection(chatPath)
          .doc(chatId)
          .collection(messagePath)
          .doc(message.id)
          .set(message.toMap());

      await _firestore.collection(chatPath).doc(chatId).update({
        'lastMessage': message.toMap(),
      });
    } catch (e, stackTrace) {
      log("Error in sendMessage: $e", stackTrace: stackTrace);
    }
  }

  @override
  Stream<List<MessageEntity>> streamMessages({
    required String chatId,
    required String chatPath,
    required String messagePath,
    int? limit,
    DocumentSnapshot? startAfterDocument,
    bool descending = true,
  }) {
    var query = _firestore
        .collection(chatPath)
        .doc(chatId)
        .collection(messagePath)
        .orderBy('timestamp', descending: descending);

    if (limit != null) {
      query = query.limit(limit);
    }

    if (startAfterDocument != null) {
      query = query.startAfterDocument(startAfterDocument);
    }

    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => MessageModel.fromMap(doc.data())).toList());
  }

  @override
  Future<void> updateLastMessage({
    required String chatId,
    required String chatPath,
    required MessageEntity message,
  }) async {
    try {
      await _firestore
          .collection(chatPath)
          .doc(chatId)
          .update({'lastMessage': message});
    } catch (e, stackTrace) {
      log("Error in updateLastMessage: $e", stackTrace: stackTrace);
    }
  }

  @override
  Future<MessageEntity?> getLastMessage({
    required String chatId,
    required String chatPath,
  }) async {
    try {
      final chatDoc = await _firestore.collection(chatPath).doc(chatId).get();
      final lastMessageMap =
          chatDoc.data()?['lastMessage'] as Map<String, dynamic>?;

      if (lastMessageMap != null) {
        return MessageModel.fromMap(lastMessageMap);
      }
      return null;
    } catch (e, stackTrace) {
      log("Error in getLastMessage: $e", stackTrace: stackTrace);
      return null;
    }
  }

  @override
  Future<List<MessageEntity>> getInitialMessages({
    required String chatId,
    required String chatPath,
    required String messagePath,
    DocumentSnapshot? startAfterDocument,
  }) async {
    try {
      var query = _firestore
          .collection(chatPath)
          .doc(chatId)
          .collection(messagePath)
          .orderBy('timestamp', descending: true)
          .limit(20);

      if (startAfterDocument != null) {
        query = query.startAfterDocument(startAfterDocument);
      }

      final snapshot = await query.get();

      return snapshot.docs
          .map((doc) => MessageModel.fromMap(doc.data()))
          .toList();
    } catch (e, stackTrace) {
      log("Error in getInitialMessages: $e", stackTrace: stackTrace);
      throw Exception("Failed to load initial messages: $e");
    }
  }

  @override
  Future<void> updateUnreadMessagesCount({
    required String chatId,
    required String userId,
    required String chatPath,
    required MessageEntity message, // استخدام MessageEntity
    bool increment = true,
  }) async {
    try {
      final chatDoc = _firestore.collection(chatPath).doc(chatId);

      final chatSnapshot = await chatDoc.get();

      if (chatSnapshot.exists) {
        final data = chatSnapshot.data() as Map<String, dynamic>;
        final currentCount = data['unreadMessagesCount']?[userId] ?? 0;

        await chatDoc.update({
          'unreadMessagesCount.$userId': increment
              ? currentCount + 1
              : (currentCount - 1).clamp(0, double.infinity),
          'lastMessage': message// تحديث آخر رسالة
        });
      }
    } catch (e, stackTrace) {
      log("Error in updateUnreadMessagesCount: $e", stackTrace: stackTrace);
    }
  }

  @override
  Future<void> resetUnreadMessagesCount({
    required String chatId,
    required String userId,
    required String chatPath,
  }) async {
    final chatDoc = _firestore.collection(chatPath).doc(chatId);

    final chatSnapshot = await chatDoc.get();

    if (chatSnapshot.exists) {
      await chatDoc.update({
        'unreadMessagesCount.$userId': 0,
      });
    }
  }

  @override
  Stream<Map<String, bool>> streamTypingStatus({
    required String chatId,
    required String chatPath,
  }) {
    return _firestore
        .collection(chatPath)
        .doc(chatId)
        .snapshots()
        .map((snapshot) {
      final typingStatus =
          snapshot.data()?['typingStatus'] as Map<String, dynamic>?;

      return typingStatus?.map((key, value) => MapEntry(key, value as bool)) ??
          {};
    });
  }

  @override
  Stream<Map<String, bool>> streamOnlineStatus({
    required String chatId,
    required String chatPath,
  }) {
    return _firestore
        .collection(chatPath)
        .doc(chatId)
        .snapshots()
        .map((snapshot) {
      final onlineStatus =
          snapshot.data()?['onlineStatus'] as Map<String, dynamic>?;

      return onlineStatus?.map((key, value) => MapEntry(key, value as bool)) ??
          {};
    });
  }

  @override
  Future<int> getUnreadMessagesCount({
    required String chatId,
    required String chatPath,
    required String uid,
  }) async {
    final chatDoc = _firestore.collection(chatPath).doc(chatId);

    final chatSnapshot = await chatDoc.get();

    if (chatSnapshot.exists) {
      final data = chatSnapshot.data() as Map<String, dynamic>;
      return data['unreadMessagesCount']?[uid] ?? 0;
    } else {
      return 0;
    }
  }
}
