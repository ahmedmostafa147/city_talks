
import '../../../View/auth/domain/entites/auth_user_entites.dart';

abstract class ChatService {
  Future<AuthUserEntites> loadUser({
    required String path,
    required String uid,
  });

  Future<List<AuthUserEntites>> loadUsersWithoutChat({
    required String path,
    required String currentUserId,
  });

  Stream<List<AuthUserEntites>> streamChatUsers({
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
