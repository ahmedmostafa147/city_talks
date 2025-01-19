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
    try {
      final userDoc = await _firestore.collection(path).doc(uid).get();

      if (!userDoc.exists) {
        throw CustomException(message: 'User not found');
      }

      final userData = userDoc.data() as Map<String, dynamic>;
      return AuthUserModel.fromJson(userData);
    } catch (e, stackTrace) {
      log("Error in loadUser: $e", stackTrace: stackTrace);
      throw CustomException(message: e.toString());
    }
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
    try {
      return _firestore
          .collection(chatPath)
          .where('participants', arrayContains: uid)
          .orderBy('updatedAt', descending: true)
          .snapshots()
          .map((chatSnapshot) {
        return chatSnapshot.docs.map((doc) {
          final data = doc.data();
          log('Raw chat data: $data');
          try {
            if (!data.containsKey('chatId')) {
              data['chatId'] = doc.id;
            }
            return ChatModel.fromMap(data);
          } catch (e) {
            log('Error parsing chat data: $e for document ${doc.id}');
            rethrow;
          }
        }).toList();
      });
    } catch (e, stackTrace) {
      log("Error in streamUserChats: $e", stackTrace: stackTrace);
      throw CustomException(message: e.toString());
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
      final chatData = {
        'chatId': chatId,
        'participants': participants,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await chatDoc.set(chatData, SetOptions(merge: true));

      log('Chat created/updated successfully: $chatId');
    } catch (e) {
      log('Error in createChatIfNotExists: $e',
          error: e, stackTrace: StackTrace.current);
      throw CustomException(
        message: 'Failed to create/update chat. Please try again later.',
      );
    }
  }
}
