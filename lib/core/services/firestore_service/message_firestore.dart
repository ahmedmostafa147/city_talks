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
      // تحويل الرسالة إلى Map
      final messageData = message.toMap();
      messageData['chatId'] = chatId;
      messageData['timestamp'] = DateTime.now().millisecondsSinceEpoch;

      // إنشاء مرجع الشات
      final chatRef = _firestore.collection(chatPath).doc(chatId);

      // إنشاء مرجع الرسائل
      final messageRef = chatRef.collection(messagePath).doc();

      // إضافة الرسالة إلى الكوليكشن
      await messageRef.set(messageData);

      // التحقق من إضافة الرسالة للكوليكشن بشكل صحيح
      final snapshot = await messageRef.get();
      if (snapshot.exists) {
        log('Message added to Firestore: ${snapshot.id}');
      } else {
        log('Failed to add message to Firestore');
      }

      // تحديث بيانات الشات
      await chatRef.update({
        'lastMessage': messageData,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      log('Message sent successfully: ${message.content}');
    } catch (e) {
      log('Error in sendMessage: $e');
      throw CustomException(
          message: 'An error occurred in sendMessage. Please try again later.');
    }
  }

  @override
  Stream<List<MessageModel>> streamMessages({
    required String chatId,
    required String chatPath,
    required String messagePath,
  }) {
    try {
      final chatRef = _firestore.collection(chatPath).doc(chatId);
      final messageRef = chatRef.collection(messagePath);

      var messages = messageRef
          .where('chatId', isEqualTo: chatId)
          .orderBy(
            'timestamp',
            descending: true,
          )
          .limit(20) // تحميل 20 رسالة فقط
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          return MessageModel.fromMap(data);
        }).toList();
      });

      return messages;
    } catch (e) {
      throw CustomException(
          message:
              'An error occurred in firebase streamMessages. Please try again later $e');
    }
  }
}
