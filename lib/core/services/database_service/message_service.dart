import '../../../View/coumminty/data/model/message_model.dart';
import '../../../View/coumminty/domain/entities/message_entity.dart';

abstract class MessageService {
  Future<void> sendMessage({
    required String chatId,
    required MessageModel message,
    required String chatPath,
    required String messagePath,
  });

  Stream<List<MessageEntity>> streamMessages({
    required String chatId,
    required String chatPath,
    required String messagePath,
  });

  Future<void> markAsDelivered(String messageId);

  Future<void> markAsRead(String messageId);

  Future<void> markMessagesAsRead(String chatId, String userId);

  Future<int> getUnreadMessagesCount(String chatId, String userId);
}
