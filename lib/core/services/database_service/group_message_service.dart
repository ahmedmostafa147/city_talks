import '../../../View/coumminty/data/model/group_message_model.dart';

abstract class GroupMessageService {
  Future<void> sendGroupMessage({
    required String groupId,
    required GroupMessageModel message,
  });

  Stream<List<GroupMessageModel>> getGroupMessages({
    required String groupId,
  });

  Future<void> markAsDelivered(String messageId, String groupId);

  Future<void> markAsRead(String messageId, String groupId);

  Future<void> markMessagesAsRead(String groupId, String userId);

  Future<int> getUnreadMessagesCount(String groupId, String userId);
}
