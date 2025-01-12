import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../View/coumminty/data/model/message_model.dart';
import '../../../View/coumminty/domain/entities/message_entity.dart';
import '../database_service/message_service.dart';

class MessageFirestore implements MessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance
    ..settings = const Settings(persistenceEnabled: true);

  @override
  @override
  Future<void> sendMessage({
    required String chatId,
    required MessageModel message,
    required String chatPath,
    required String messagePath,
  }) async {
    await _firestore
        .collection(chatPath)
        .doc(chatId)
        .collection(messagePath)
        .doc(message.id)
        .set(message.toMap());
  }

  @override
  Stream<List<MessageEntity>> streamMessages({
    required String chatId,
    required String chatPath,
    required String messagePath,
    int? limit,
    DateTime? startAfter,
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

    if (startAfter != null) {
      query = query.startAfter([startAfter.millisecondsSinceEpoch]);
    }

    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => MessageModel.fromJson(doc.data())).toList());
  }

  @override
  Future<void> updateLastMessage({
    required String chatId,
    required String currentUserId,
    required String receiverId,
    required String chatPath,
    required String message,
    required DateTime timestamp,
  }) async {
    final lastMessageData = {
      "lastMessage": {
        "content": message,
        "timestamp": timestamp.millisecondsSinceEpoch,
        "senderId": currentUserId,
        "receiverId": receiverId,
      },
    };
    await _firestore
        .collection(
          chatPath,
        )
        .doc(chatId)
        .update(lastMessageData);
  }

  @override
  Future<Map<String, dynamic>?> getLastMessage({
    required String chatId,
    required String chatPath,
  }) async {
    final chatDoc = await _firestore.collection(chatPath).doc(chatId).get();
    return chatDoc.data()?['lastMessage'] as Map<String, dynamic>?;
  }

  @override
  Future<List<MessageEntity>> getInitialMessages({
    required String chatId,
    required String chatPath,
    required String messagePath,
  }) async {
    final snapshot = await _firestore
        .collection(chatPath)
        .doc(chatId)
        .collection(messagePath)
        .orderBy('timestamp', descending: true)
        .limit(20)
        .get();

    return snapshot.docs
        .map((doc) => MessageModel.fromJson(doc.data()))
        .toList();
  }

  @override
  Future<void> updateUnreadMessagesCount({
    required String chatId,
    required String userId,
    required String chatPath,
    bool increment = true,
  }) async {
    final chatDoc = _firestore.collection(chatPath).doc(chatId);

    final chatSnapshot = await chatDoc.get();

    if (chatSnapshot.exists) {
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(chatDoc);
        final data = snapshot.data() as Map<String, dynamic>;
        final currentCount = data['unreadMessagesCount']?[userId] ?? 0;

        transaction.update(chatDoc, {
          'unreadMessagesCount.$userId': increment
              ? currentCount + 1
              : (currentCount - 1).clamp(0, double.infinity),
        });
      });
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
