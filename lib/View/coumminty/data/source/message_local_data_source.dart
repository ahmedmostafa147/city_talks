import 'package:hive/hive.dart';

import '../model/message_model.dart';

class MessageLocalDataSource {
  final Box<MessageModel> _messageBox = Hive.box<MessageModel>('messages');

  Future<void> saveMessage(MessageModel message) async {
    await _messageBox.put(message.id, message);
  }

  List<MessageModel> getMessages(String chatId) {
    return _messageBox.values
        .where((message) => message.chatId == chatId)
        .toList();
  }

  Future<void> deleteMessage(String messageId) async {
    await _messageBox.delete(messageId);
  }
}
