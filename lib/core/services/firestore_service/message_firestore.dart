import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../View/coumminty/data/model/message_model.dart';
import '../../../View/coumminty/domain/entities/message_entity.dart';
import '../../error/exceptions.dart';
import '../database_service/message_service.dart';

class MessageFirestore implements MessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance
    ..settings = const Settings(persistenceEnabled: true);

  @override
  Future<void> sendMessage({
    required String chatId,
    required MessageModel message,
    required String chatPath,
    required String messagePath,
  }) async {
    try {
      if (chatId.isEmpty || chatPath.isEmpty || messagePath.isEmpty) {
        throw CustomException(message: 'Invalid parameters provided.');
      }

      final chatRef = _firestore.collection(chatPath).doc(chatId);
      final messageRef = chatRef.collection(messagePath).doc(message.id);

      final messageMap = message.toMap();
      messageMap['timestamp'] =
          FieldValue.serverTimestamp(); // تأكيد على استخدام serverTimestamp

      await messageRef.set(messageMap);

      final snapshot = await messageRef.get();
      if (snapshot.exists) {
        log('Message added to Firestore: ${snapshot.id}');
      } else {
        log('Failed to add message to Firestore');
      }

      await messageRef.update({
        'status': MessageStatus.sent.toString().split('.').last,
      });

      // Update chat's last message with the sent status
      await chatRef.update({
        'lastMessage': {
          ...messageMap,
          'status': MessageStatus.sent.toString().split('.').last
        },
        'updatedAt': FieldValue.serverTimestamp(),
      });

      log('Message sent successfully: ${message.content}');
      await messageRef.update({
        'status': MessageStatus.sent.toString().split('.').last,
      });
    } catch (e) {
      log('Error in sendMessage: $e', error: e, stackTrace: StackTrace.current);
      throw CustomException(
        message: 'An error occurred in sendMessage. Please try again later.',
      );
    }
  }

  @override
  Stream<List<MessageModel>> streamMessages({
    required String chatId,
    required String chatPath,
    required String messagePath,
  }) {
    try {
      if (chatId.isEmpty || chatPath.isEmpty || messagePath.isEmpty) {
        throw CustomException(message: 'Invalid parameters provided.');
      }

      final chatRef = _firestore.collection(chatPath).doc(chatId);
      final messageRef = chatRef.collection(messagePath);

      return messageRef
          .where('chatId', isEqualTo: chatId)
          .orderBy('timestamp', descending: true)
          .limit(20)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          try {
            final data = doc.data();
            return MessageModel.fromMap(data);
          } catch (e) {
            log('Error parsing message: $e', error: e);
            throw CustomException(
                message:
                    'An error occurred in firebase streamMessages. Please try again later.');
          }
        }).toList();
      });
    } catch (e) {
      throw CustomException(
          message:
              'An error occurred in firebase streamMessages. Please try again later $e');
    }
  }

  @override
  Future<void> markAsDelivered(String messageId) async {
    try {
      await _firestore.collection('messages').doc(messageId).update({
        'status': MessageStatus.delivered.toString().split('.').last,
      });
      log('Message marked as delivered: $messageId');
    } catch (e) {
      log('Error in markAsDelivered: $e');
      throw CustomException(message: 'Failed to mark message as delivered.');
    }
  }

  @override
  Future<void> markAsRead(String messageId) async {
    try {
      await _firestore.collection('messages').doc(messageId).update({
        'status': MessageStatus.read.toString().split('.').last,
      });
      log('Message marked as read: $messageId');
    } catch (e) {
      log('Error in markAsRead: $e');
      throw CustomException(message: 'Failed to mark message as read.');
    }
  }

  @override
  Future<void> markMessagesAsRead(String chatId, String userId) async {
    try {
      final snapshot = await _firestore
          .collection('chats/$chatId/messages')
          .where('receiverId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      for (final doc in snapshot.docs) {
        await doc.reference.update({'isRead': true});
      }
    } catch (e) {
      throw CustomException(message: 'Failed to mark messages as read: $e');
    }
  }

  @override
  Future<int> getUnreadMessagesCount(String chatId, String userId) async {
    try {
      final snapshot = await _firestore
          .collection('chats/$chatId/messages')
          .where('receiverId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      log('Unread messages count: ${snapshot.docs.length}');
      return snapshot.docs.length;
    } catch (e) {
      log('Error in getUnreadMessagesCount: $e');
      throw CustomException(message: 'Failed to get unread messages count: $e');
    }
  }
}
