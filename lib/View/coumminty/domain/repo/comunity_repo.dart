import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../auth/domain/entites/auth_user_entites.dart';
import '../entities/chat_entity.dart';
import '../entities/message_entity.dart';

abstract class ChatRepository {
  Future<Either<Failure, AuthUserEntites>> loadUser({
    required String uid,
  });

  Future<Either<Failure, List<AuthUserEntites>>> loadUsersWithoutChat({
    required String currentUserId,
  });

  Stream<Either<Failure, List<ChatEntity>>> streamChatUsers({
    required String uid,
  });
}

abstract class MessageRepository {
  Future<Either<Failure, void>> sendMessage({
    required ChatEntity chat,
    required MessageEntity message,
  });

  Stream<Either<Failure, List<MessageEntity>>> getMessages(
      {required ChatEntity chat});
}
