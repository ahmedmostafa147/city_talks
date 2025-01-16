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
      final messageData = message.toMap();
      messageData['chatId'] = chatId;

      await _firestore.collection(messagePath).add(message.toMap());
      log('Message sent successfully: ${message.content}');
    } catch (e) {
      log(message.toString());
      throw CustomException(
          message: 'An error occurred sendMessage . Please try again later $e');
    }
  }

  @override
  Stream<List<MessageModel>> streamMessages({
    required String chatId,
    required String chatPath,
    required String messagePath,
  }) {
    try {
      var messages = _firestore
          .collection(messagePath)
          .where('chatId', isEqualTo: chatId)
          .orderBy(
            'timestamp',
            descending: true,
          )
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
