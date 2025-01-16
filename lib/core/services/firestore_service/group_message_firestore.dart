import 'dart:developer';
import 'package:city_talks/core/error/exceptions.dart';
import '../../../View/coumminty/data/model/group_message_model.dart';
import '../database_service/group_message_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GroupMessageFirestore extends GroupMessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<void> createGroupMessage({
    required GroupMessageModel groupMessage,
  }) async {
    try {
      await _firestore
          .collection('groups/${groupMessage.groupId}/messages')
          .doc(groupMessage.id)
          .set(groupMessage.toJson());

      log('GroupMessage created successfully');
    } catch (e) {
      throw CustomException(
          message:
              'An error occurred createGroupMessage . Please try again later $e');
    }
  }

  @override
  Stream<List<GroupMessageModel>> getGroupMessages({
    required String groupId,
  }) {
    try {
      var messages = _firestore
          .collection('groups/$groupId/messages')
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => GroupMessageModel.fromJson(doc.data()))
              .toList())
          .distinct();

      log('GroupMessages retrieved successfully');

      return messages;
    } catch (e) {
      throw CustomException(
          message:
              'An error occurred in firebase getGroupMessages. Please try again later $e');
    }
  }
}
