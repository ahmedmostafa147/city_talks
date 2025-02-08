import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../View/coumminty/data/model/chat_model.dart';

import '../../../View/auth/data/model/auth_user_model.dart';

abstract class ChatService {
  Future<AuthUserModel> loadUser({
    required String path,
    required String uid,
  });

  Future<List<AuthUserModel>> loadAvailableUsers({
    required String usersCollectionPath,
    required String chatsCollectionPath,
    required String currentUserId,
  });

  Stream<List<ChatModel>> getChats({
    required String uid,
    required String chatPath,
    DocumentSnapshot? lastDocument,
  });
  Future<void> createChatIfNotExists({
    required String chatId,
    required String chatPath,
    required List<String> participants,
  });
}
