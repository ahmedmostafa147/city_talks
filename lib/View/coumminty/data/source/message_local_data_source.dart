import 'package:hive/hive.dart';

import '../model/message_model.dart';

class MessageLocalDataSource {
  final Box<MessageModel> messageBox;

  MessageLocalDataSource(this.messageBox);

  Future<void> saveMessage(MessageModel message) async {
    await messageBox.put(message.id, message);
  }

  List<MessageModel> getMessages(String chatId) {
    return messageBox.values
        .where((message) => message.chatId == chatId)
        .toList();
  }

  Future<void> deleteMessage(String messageId) async {
    await messageBox.delete(messageId);
  }

  Future<void> clearMessages() async {
    await messageBox.clear();
  }
}
