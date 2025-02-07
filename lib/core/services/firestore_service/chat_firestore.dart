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
    required String path,
    required String currentUserId,
  }) async {
    try {
      final chatsSnapshot = await _firestore
          .collection(path)
          .where('participants', arrayContains: currentUserId)
          .get();

      final usersWithChat = chatsSnapshot.docs.isNotEmpty
          ? chatsSnapshot.docs
              .map((doc) =>
                  (doc.data()?['participants'] as List<dynamic>? ?? [])
                      .cast<String>())
              .expand((participants) => participants)
              .toSet()
          : <String>{};

      final allUsersSnapshot = await _firestore
          .collection(path)
          .where(FieldPath.documentId, whereNotIn: usersWithChat.toList())
          .get();

      return allUsersSnapshot.docs
          .map((doc) => AuthUserModel.fromJson(doc.data()!))
          .where((user) =>
              !usersWithChat.contains(user.uId) && user.uId != currentUserId)
          .toList();
    } catch (e, stackTrace) {
      log("Error in loadAvailableUsers: $e", stackTrace: stackTrace);
      rethrow;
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
