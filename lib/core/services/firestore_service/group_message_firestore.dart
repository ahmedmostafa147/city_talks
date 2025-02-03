import 'dart:developer';
import '../../../View/coumminty/domain/entities/group_message_entity.dart';
import '../../error/exceptions.dart';
import '../../../View/coumminty/data/model/group_message_model.dart';
import '../database_service/group_message_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GroupMessageFirestore extends GroupMessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<void> sendGroupMessage({
    required String groupId,
    required GroupMessageModel message,
  }) async {
    try {
      if (groupId.isEmpty) {
        throw CustomException(message: 'Invalid groupId provided.');
      }

      final groupRef = _firestore.collection('groups').doc(groupId);
      final messageRef = groupRef.collection('messages').doc(message.id);

      final messageMap = message.toJson();
      messageMap['timestamp'] = FieldValue.serverTimestamp();

      // تحديث حالة الرسالة إلى "جاري الارسال"
      messageMap['status'] =
          MessageGroupStatus.sending.toString().split('.').last;
      await messageRef.set(messageMap);

      // تحديث حالة الرسالة إلى "تم الارسال"
      await messageRef.update({
        'status': MessageGroupStatus.sent.toString().split('.').last,
      });

      // تحديث آخر رسالة في الجروب
      await groupRef.update({
        'lastMessage': {
          ...messageMap,
          'status': MessageGroupStatus.sent.toString().split('.').last
        },
        'updatedAt': FieldValue.serverTimestamp(),
      });

      log('Group message sent successfully: ${message.content}');
    } catch (e) {
      log('Error in sendGroupMessage: $e',
          error: e, stackTrace: StackTrace.current);
      throw CustomException(
        message:
            'An error occurred in sendGroupMessage. Please try again later.',
      );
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
      log('Group message marked as delivered: $messageId');
    } catch (e) {
      log('Error in markAsDelivered: $e');
      throw CustomException(
          message: 'Failed to mark group message as delivered.');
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
      log('Group message marked as read: $messageId');
    } catch (e) {
      log('Error in markAsRead: $e');
      throw CustomException(message: 'Failed to mark group message as read.');
    }
  }

  @override
  Future<void> markMessagesAsRead(String groupId, String userId) async {
    try {
      final snapshot = await _firestore
          .collection('groups/$groupId/messages')
          .where('receiverId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      for (final doc in snapshot.docs) {
        await doc.reference.update({
          'isRead': true,
          'status': MessageGroupStatus.read.toString().split('.').last,
        });
      }
      log('Group messages marked as read for user: $userId');
    } catch (e) {
      log('Error in markMessagesAsRead: $e');
      throw CustomException(
          message: 'Failed to mark group messages as read: $e');
    }
  }

  @override
  Future<int> getUnreadMessagesCount(String groupId, String userId) async {
    try {
      final snapshot = await _firestore
          .collection('groups/$groupId/messages')
          .where('receiverId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      log('Unread group messages count: ${snapshot.docs.length}');
      return snapshot.docs.length;
    } catch (e) {
      log('Error in getUnreadMessagesCount: $e');
      throw CustomException(
          message: 'Failed to get unread group messages count: $e');
    }
  }
}
