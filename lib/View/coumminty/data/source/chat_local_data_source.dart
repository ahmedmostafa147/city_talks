import 'package:city_talks/View/coumminty/data/model/chat_model.dart';
import 'package:hive/hive.dart';

import '../model/message_model.dart';

class ChatLocalDataSource {
  final Box<ChatModel> _chatBox = Hive.box<ChatModel>('chats');

  Future<void> saveChat(ChatModel chat) async {
    await _chatBox.put(chat.chatId, chat);
  }

  List<ChatModel> getAllChats() {
    return _chatBox.values.toList();
  }

  Future<void> updateLastMessage(String chatId, MessageModel message) async {
    final chat = _chatBox.get(chatId);
    if (chat != null) {
      chat.lastMessage = message;
      await saveChat(chat);
    }
  }
}
