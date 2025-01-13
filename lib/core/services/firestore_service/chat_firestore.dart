import 'dart:convert';
import 'dart:developer';

import 'package:city_talks/View/auth/domain/entites/auth_user_entites.dart';
import 'package:city_talks/core/services/database_service/chat_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../View/auth/data/model/auth_user_model.dart';
import '../user_cache/user_cache_manager.dart';

class ChatFirestore implements ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance
    ..settings = const Settings(persistenceEnabled: true);
  final UserCacheManager _userCacheManager;

  ChatFirestore(SharedPreferences prefs)
      : _userCacheManager = UserCacheManager(prefs);

  @override
  Future<AuthUserModel> loadUser({
    required String path,
    required String uid,
  }) async {
    final userDoc = await _firestore.collection(path).doc(uid).get();

    if (!userDoc.exists) {
      throw UserNotFoundException('User not found');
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
      throw ChatServiceException('Failed to load users without chat: $e');
    }
  }

  @override
  Stream<List<AuthUserModel>> streamChatUsers({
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

        final participantIds = _getParticipantIds(chatSnapshot, uid);

        if (participantIds.isEmpty) return [];

        final usersSnapshot = await _firestore
            .collection(userPath)
            .where('uId', whereIn: participantIds.toList())
            .get()
            .timeout(Duration(seconds: 10));

        return usersSnapshot.docs
            .map((doc) => AuthUserModel.fromJson(doc.data()))
            .toList();
      } catch (e, stackTrace) {
        log("Error in streamChatUsers (Data Source): $e",
            stackTrace: stackTrace);
        throw ChatServiceException('Failed to stream chat users: $e');
      }
    });
  }

  Set<String> _getParticipantIds(QuerySnapshot chatSnapshot, String uid) {
    return chatSnapshot.docs.expand((doc) {
      List<String> participants = List<String>.from(
          (doc.data()! as Map<String, dynamic>)['participants']);
      participants.remove(uid);
      return participants;
    }).toSet();
  }

  @override
  Future<void> createChatIfNotExists({
    required String chatId,
    required String chatPath,
    required List<String> participants,
  }) async {
    await _firestore.collection(chatPath).doc(chatId).set({
      'participants': participants,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}

class UserNotFoundException implements Exception {
  final String message;
  UserNotFoundException(this.message);
}

class ChatServiceException implements Exception {
  final String message;
  ChatServiceException(this.message);
}
