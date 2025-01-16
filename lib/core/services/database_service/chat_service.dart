import 'package:city_talks/View/coumminty/data/model/chat_model.dart';

import '../../../View/auth/data/model/auth_user_model.dart';

abstract class ChatService {
  Future<AuthUserModel> loadUser({
    required String path,
    required String uid,
  });

  Future<List<AuthUserModel>> loadUsersWithoutChat({
    required String path,
    required String currentUserId,
  });

  Stream<List<ChatModel>> streamUserChats({
    required String uid,
    required String chatPath,
    required String userPath,
  });
  Future<void> createChatIfNotExists({
    required String chatId,
    required String chatPath,
    required List<String> participants,
  });
}
