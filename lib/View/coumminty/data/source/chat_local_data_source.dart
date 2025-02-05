import 'package:city_talks/View/coumminty/data/model/chat_model.dart';
import 'package:hive/hive.dart';

import '../model/message_model.dart';

class ChatLocalDataSource {
  final Box<ChatModel> chatBox;

  ChatLocalDataSource(this.chatBox);

  Future<void> saveChat(ChatModel chat) async {
    await chatBox.put(chat.chatId, chat);
  }

  List<ChatModel> getAllChats() {
    return chatBox.values.toList();
  }

  Future<void> updateLastMessage(String chatId, MessageModel message) async {
    final chat = chatBox.get(chatId);
    if (chat != null) {
      chat.lastMessage = message;
      await saveChat(chat);
    }
  }
}
