import 'dart:developer';

import '../../error/exceptions.dart';

import '../../../View/coumminty/data/model/chat_model.dart';
import '../database_service/chat_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../View/auth/data/model/auth_user_model.dart';

class ChatFirestore implements ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance
    ..settings = const Settings(persistenceEnabled: true);

  @override
  Future<AuthUserModel> loadUser({
    required String path,
    required String uid,
  }) async {
    try {
      final userDoc = await _firestore.collection(path).doc(uid).get();
      if (!userDoc.exists) {
        throw CustomException(message: 'User not found');
      }
      final userData = userDoc.data()!;
      return AuthUserModel.fromJson(userData);
    } catch (e, stackTrace) {
      log("Error in loadUser: $e", stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Future<List<AuthUserModel>> loadAvailableUsers({
    required String usersCollectionPath, // مسار مجموعة المستخدمين
    required String chatsCollectionPath, // مسار مجموعة المحادثات
    required String currentUserId,
  }) async {
    try {
      // 1. جلب المحادثات للمستخدم الحالي من مجموعة المحادثات
      final chatsSnapshot = await _firestore
          .collection(chatsCollectionPath)
          .where('participants', arrayContains: currentUserId)
          .get();

      // 2. استخراج كل الـ userIds اللي شاركوا في المحادثات (باستبعاد المستخدم الحالي)
      final Set<String> excludedUserIds = {};
      for (var doc in chatsSnapshot.docs) {
        final data = doc.data();
        final participants = data['participants'] as List<dynamic>? ?? [];
        for (var participant in participants) {
          if (participant is String && participant != currentUserId) {
            excludedUserIds.add(participant);
          }
        }
      }

      // 3. تأكد من استبعاد المستخدم الحالي برضه
      excludedUserIds.add(currentUserId);

      // 4. جلب المستخدمين من users collection باستبعاد المستخدمين اللي في excludedUserIds
      // نستخدم whereNotIn لو حجم القائمة أقل من أو يساوي 10
      if (excludedUserIds.isNotEmpty && excludedUserIds.length <= 10) {
        final availableUsersSnapshot = await _firestore
            .collection(usersCollectionPath)
            .where(FieldPath.documentId, whereNotIn: excludedUserIds.toList())
            .get();

        return availableUsersSnapshot.docs
            .map((doc) => AuthUserModel.fromJson(doc.data()))
            .toList();
      } else {
        // لو القائمة أكبر من 10، نجيب كل المستخدمين ونفلترهم يدويًا
        final allUsersSnapshot =
            await _firestore.collection(usersCollectionPath).get();
        return allUsersSnapshot.docs
            .map((doc) => AuthUserModel.fromJson(doc.data()))
            .where((user) => !excludedUserIds.contains(user.uId))
            .toList();
      }
    } catch (e, stackTrace) {
      log("Error in loadAvailableUsers: $e", stackTrace: stackTrace);
      throw CustomException(message: e.toString());
    }
  }

  @override
  Stream<List<ChatModel>> getChats({
    required String uid,
    required String chatPath,
    DocumentSnapshot? lastDocument,
    int limit = 20,
  }) {
    try {
      var query = _firestore
          .collection(chatPath)
          .where('participants', arrayContains: uid)
          .orderBy('updatedAt', descending: true)
          .limit(limit);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      return query.snapshots().map((chatSnapshot) {
        return chatSnapshot.docs.map((doc) {
          final data = doc.data();
          return ChatModel.fromMap(data);
        }).toList();
      });
    } catch (e, stackTrace) {
      log("Error in getChats: $e", stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> createChatIfNotExists({
    required String chatId,
    required String chatPath,
    required List<String> participants,
  }) async {
    try {
      final chatDoc = _firestore.collection(chatPath).doc(chatId);
      final chatSnapshot = await chatDoc.get();

      if (!chatSnapshot.exists) {
        await chatDoc.set({
          'chatId': chatId,
          'participants': participants,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await chatDoc.update({'updatedAt': FieldValue.serverTimestamp()});
      }
    } catch (e, stackTrace) {
      log('Error in createChatIfNotExists: $e',
          error: e, stackTrace: stackTrace);
      throw CustomException(
        message: 'Failed to create/update chat. Please try again later.',
      );
    }
  }
}
