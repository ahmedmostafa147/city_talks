import 'dart:developer';

import 'package:city_talks/View/coumminty/data/model/chat_model.dart';
import 'package:hive/hive.dart';

import '../../domain/entities/chat_entity.dart';
import '../model/message_model.dart';

class ChatLocalDataSource {
  final Box<ChatModel> chatBox;

  ChatLocalDataSource(this.chatBox);

  /// حفظ محادثة في Hive
  Future<void> saveChat(ChatModel chat) async {
    try {
      await chatBox.put(chat.chatId, chat);
    } catch (e) {
      log("Error saving chat: $e");
      rethrow;
    }
  }

  /// الحصول على المحادثات المقسمة (Pagination)
  Stream<List<ChatModel>> getPaginatedChats(
      {int limit = 20, String? lastDocumentId}) async* {
    try {
      final chats = chatBox.values
          .whereType<ChatModel>()
          .toList()
          .skip(lastDocumentId != null ? 1 : 0)
          .take(limit)
          .toList();
      yield chats;
    } catch (e) {
      log("Error fetching paginated chats: $e");
      rethrow;
    }
  }

  /// تحديث الرسالة الأخيرة في محادثة
  Future<void> updateLastMessage(String chatId, MessageModel message) async {
    try {
      if (!chatBox.containsKey(chatId)) {
        throw Exception("Chat with ID $chatId does not exist.");
      }
      final existingChat = chatBox.get(chatId)!;
      final updatedChat = ChatModel.fromEntity(existingChat.copyWith(
        lastMessage: message,
        updatedAt: DateTime.now(),
      ));
      await chatBox.put(chatId, updatedChat);
    } catch (e) {
      log("Error updating last message: $e");
      rethrow;
    }
  }

  /// تزامن البيانات مع الخادم البعيد
  Future<void> syncWithRemote(List<ChatEntity> remoteChats) async {
    try {
      final localChats = chatBox.values.toList();
      final localChatIds = localChats.map((chat) => chat.chatId).toSet();
      final remoteChatIds = remoteChats.map((chat) => chat.chatId).toSet();

      final newChats =
          remoteChats.where((chat) => !localChatIds.contains(chat.chatId));
      final updatedChats =
          remoteChats.where((chat) => localChatIds.contains(chat.chatId));

      // حفظ المحادثات الجديدة
      await Future.wait(
          newChats.map((chat) => saveChat(ChatModel.fromEntity(chat))));

      // تحديث المحادثات الموجودة
      for (final chat in updatedChats) {
        final localChat = chatBox.get(chat.chatId);
        if (localChat != null &&
            chat.updatedAt!.isAfter(localChat.updatedAt!)) {
          await saveChat(ChatModel.fromEntity(chat));
        }
      }
    } catch (e) {
      log("Error syncing with remote: $e");
      rethrow;
    }
  }

  /// إدارة الحالة عند عدم وجود اتصال بالإنترنت
  Future<void> handleOfflineUpdates(List<MessageModel> offlineMessages) async {
    try {
      for (final message in offlineMessages) {
        final chatId = message.chatId;
        if (chatBox.containsKey(chatId)) {
          await updateLastMessage(chatId, message);
        } else {
          final newChat = ChatModel(
            chatId: chatId,
            participants: [message.senderId, message.receiverId],
            createdAt: DateTime.now(),
            lastMessage: message,
            updatedAt: DateTime.now(),
          );
          await saveChat(newChat);
        }
      }
    } catch (e) {
      log("Error handling offline updates: $e");
      rethrow;
    }
  }
}
