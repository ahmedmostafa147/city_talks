import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../View/coumminty/data/model/message_model.dart';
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

      await chatRef.update({
        'lastMessage': messageMap,
        'updatedAt': FieldValue.serverTimestamp(),
        'chatId': chatId, // تأكيد على وجود chatId
      });

      log('Message sent successfully: ${message.content}');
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
}
