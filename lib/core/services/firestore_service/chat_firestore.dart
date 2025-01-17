import 'dart:developer';

import '../../../View/coumminty/data/model/message_model.dart';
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
    final userDoc = await _firestore.collection(path).doc(uid).get();

    if (!userDoc.exists) {
      throw CustomException(message: 'User not found');
    }

    final userData = userDoc.data() as Map<String, dynamic>;
    return AuthUserModel.fromJson(userData);
  }

  @override
  Future<List<AuthUserModel>> loadUsersWithoutChat({
    required String path,
    required String currentUserId,
  }) async {
    try {
      final chatsSnapshot = await _firestore
          .collection('chats')
          .where('participants', arrayContains: currentUserId)
          .get();

      final usersWithChat = chatsSnapshot.docs.isNotEmpty
          ? chatsSnapshot.docs
              .map((doc) => (doc.data())['participants'] as List<dynamic>)
              .expand((participants) => participants)
              .toSet()
          : <String>{};

      usersWithChat.remove(currentUserId);

      final allUsersSnapshot = await _firestore.collection(path).get();

      final users = allUsersSnapshot.docs
          .map((doc) => AuthUserModel.fromJson(doc.data()))
          .where((user) => !usersWithChat.contains(user.uId))
          .where((user) => user.uId != currentUserId)
          .toList();

      return users;
    } catch (e, stackTrace) {
      log("Error in loadUsersWithoutChat: $e", stackTrace: stackTrace);
      throw CustomException(message: e.toString());
    }
  }

  @override
  Stream<List<ChatModel>> streamUserChats({
    required String uid,
    required String chatPath,
    required String userPath,
  }) {
    return _firestore
        .collection(chatPath)
        .where('participants', arrayContains: uid)
        .snapshots()
        .map((chatSnapshot) {
      return chatSnapshot.docs.map((doc) {
        final data = doc.data();
        return ChatModel(
          chatId: doc.id, // استخدام document ID كـ chatId
          participants: List<String>.from(data['participants'] ?? []),
          createdAt: (data['createdAt'] as Timestamp).toDate(),
          lastMessage: data['lastMessage'] != null
              ? MessageModel.fromJson(data['lastMessage'])
              : null,
        );
      }).toList();
    });
  }

  @override
  Future<void> createChatIfNotExists({
    required String chatId,
    required String chatPath,
    required List<String> participants,
  }) async {
    final chatDoc = _firestore.collection(chatPath).doc(chatId);
    await chatDoc.set({
      'participants': participants,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
