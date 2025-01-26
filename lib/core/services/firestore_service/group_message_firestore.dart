import 'dart:developer';
import '../../../View/coumminty/domain/entities/group_message_entity.dart';
import '../../error/exceptions.dart';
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
      final messageMap = groupMessage.toJson();
      messageMap['timestamp'] = FieldValue.serverTimestamp();

      // إضافة الرسالة الجديدة
      await _firestore
          .collection('groups/${groupMessage.groupId}/messages')
          .doc(groupMessage.id)
          .set(messageMap);

      // تحديث lastMessage في وثيقة الجروب
      await _firestore.collection('groups').doc(groupMessage.groupId).update({
        'lastMessage': messageMap,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      log('GroupMessage created and lastMessage updated successfully');
    } catch (e) {
      throw CustomException(
          message: 'An error occurred while creating group message: $e');
    }
  }

  @override
  Stream<List<GroupMessageModel>> getGroupMessages({
    required String groupId,
  }) {
    try {
      return _firestore
          .collection('groups/$groupId/messages')
          .orderBy('timestamp', descending: true)
          .limit(20)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          try {
            return GroupMessageModel.fromJson(doc.data());
          } catch (e) {
            log('Error parsing message: $e', error: e);
            throw CustomException(
                message: 'An error occurred while parsing group messages.');
          }
        }).toList();
      });
    } catch (e) {
      throw CustomException(
          message: 'An error occurred while fetching group messages: $e');
    }
  }

  @override
  Future<void> markAsDelivered(String messageId, String groupId) async {
    try {
      await _firestore
          .collection('groups/$groupId/messages')
          .doc(messageId)
          .update({
        'status': MessageGroupStatus.delivered.toString().split('.').last,
      });
    } catch (e) {
      throw CustomException(message: 'Failed to mark message as delivered.');
    }
  }

  @override
  Future<void> markAsRead(String messageId, String groupId) async {
    try {
      await _firestore
          .collection('groups/$groupId/messages')
          .doc(messageId)
          .update({
        'status': MessageGroupStatus.read.toString().split('.').last,
      });
    } catch (e) {
      throw CustomException(message: 'Failed to mark message as read.');
    }
  }
}
