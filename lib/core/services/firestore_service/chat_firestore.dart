import 'dart:developer';

import '../../../View/auth/domain/entites/auth_user_entites.dart';
import '../database_service/chat_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../View/auth/data/model/auth_user_model.dart';

class ChatFirestore implements ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance
    ..settings = const Settings(persistenceEnabled: true);

  @override
  Future<AuthUserEntites> loadUser({
    required String path,
    required String uid,
  }) async {
    final userDoc = await _firestore.collection(path).doc(uid).get();

    if (!userDoc.exists) {
      throw Exception('User not found');
    }

    final userData = userDoc.data() as Map<String, dynamic>;
    return AuthUserModel.fromJson(userData);
  }

  @override
  Future<List<AuthUserEntites>> loadUsersWithoutChat({
    required String path,
    required String currentUserId,
  }) async {
    try {
      final allUsersSnapshot = await _firestore.collection(path).get();
      final allUsers = allUsersSnapshot.docs
          .map((doc) => AuthUserModel.fromJson(doc.data()))
          .where((user) => user.uId != currentUserId)
          .toList();

      final chatsSnapshot = await _firestore
          .collection('chats')
          .where('participants', arrayContains: currentUserId)
          .get();

      final usersWithChat = chatsSnapshot.docs
          .map((doc) => (doc.data())['participants'] as List<dynamic>)
          .expand((participants) => participants)
          .toSet();

      return allUsers
          .where((user) => !usersWithChat.contains(user.uId))
          .toList();
    } catch (e) {
      throw Exception('Failed to load users without chat: $e');
    }
  }

  @override
  Stream<List<AuthUserEntites>> streamChatUsers({
    required String uid,
    required String chatPath,
    required String userPath,
  }) {
    return _firestore
        .collection(chatPath)
        .where('participants', arrayContains: uid)
        .snapshots()
        .asyncMap((chatSnapshot) async {
      try {
        if (chatSnapshot.docs.isEmpty) return [];

        Set<String> participantIds = chatSnapshot.docs.expand((doc) {
          List<String> participants =
              List<String>.from(doc.data()['participants']);
          participants.remove(uid);
          return participants;
        }).toSet();

        if (participantIds.isEmpty) return [];

        final usersSnapshot = await _firestore
            .collection(userPath)
            .where('uId', whereIn: participantIds.toList())
            .get();

        return usersSnapshot.docs
            .map((doc) => AuthUserModel.fromJson(doc.data()))
            .toList();
      } catch (e) {
        log("Error in streamChatUsers (Data Source): $e");
        return [];
      }
    });
  }

  @override
  Future<void> createChatIfNotExists({
    required String chatId,
    required String chatPath,
    required List<String> participants,
  }) async {
    final chatDoc = _firestore.collection(chatPath).doc(chatId);
    final chatSnapshot = await chatDoc.get();

    if (!chatSnapshot.exists) {
      await chatDoc.set({
        'participants': participants,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
