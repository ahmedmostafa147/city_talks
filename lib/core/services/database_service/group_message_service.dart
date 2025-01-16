import '../../../View/coumminty/data/model/group_message_model.dart';

abstract class GroupMessageService {
  Future<void> createGroupMessage({
    required GroupMessageModel groupMessage,
   
  });

  Stream<List<GroupMessageModel>> getGroupMessages(
      {required String groupId, });
}
