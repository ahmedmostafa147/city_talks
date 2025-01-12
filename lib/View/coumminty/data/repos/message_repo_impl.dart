import 'dart:developer';

import '../model/message_model.dart';
import '../../../../core/services/database_service/message_service.dart';
import 'package:dartz/dartz.dart';


import '../../../../core/backend/endpoints.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/services/database_service/chat_service.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repo/comunity_repo.dart';

class MessageRepoImpl extends MeesageRepository {
  final MessageService _messageService;
  final ChatService _chatService;

  MessageRepoImpl(this._messageService, this._chatService);
  @override
  Future<Either<Failure, void>> sendMessage({
    required String chatId,
    required String currentUserId,
    required MessageModel message,
    required String userId2,
  }) async {
    try {
      await _chatService.createChatIfNotExists(
        chatId: chatId,
        chatPath: EndPoints.chats,
        participants: [currentUserId, userId2],
      );
      await _messageService.sendMessage(
        chatId: chatId,
        message: message,
        chatPath: EndPoints.chats,
        messagePath: EndPoints.messages,
      );

      return right(null);
    } catch (e, stackTrace) {
      log("Error in sendMessage: $e", stackTrace: stackTrace);
      return left(
          ServerFailure("An error occurred while sending the message."));
    }
  }

  @override
  Stream<Either<Failure, List<MessageEntity>>> getMessages({
    required String chatId,
  }) async* {
    try {
      final messagesStream = _messageService.streamMessages(
        chatId: chatId,
        chatPath: EndPoints.chats,
        messagePath: EndPoints.messages,
      );

      yield* messagesStream.map(
        (messages) => Right(messages),
      );
    } catch (e, stackTrace) {
      log("Error in getMessages: $e", stackTrace: stackTrace);
      yield Left(ServerFailure("An error occurred while fetching messages."));
    }
  }

  @override
  String getChatRoomId(String currentUserId, String receiverId) {
    if (currentUserId.hashCode > receiverId.hashCode) {
      return "${currentUserId}_$receiverId";
    } else {
      return "${receiverId}_$currentUserId";
    }
  }

  @override
  Future<Either<Failure, void>> updateLastMessage({
    required String currentUserId,
    required String receiverId,
    required String message,
    required DateTime timestamp,
  }) async {
    try {
      await _messageService.updateLastMessage(
        chatId: getChatRoomId(currentUserId, receiverId),
        currentUserId: currentUserId,
        receiverId: receiverId,
        chatPath: EndPoints.chats,
        message: message,
        timestamp: timestamp,
      );

      return right(null);
    } catch (e, stackTrace) {
      log("Error in updateLastMessage: $e", stackTrace: stackTrace);
      return left(
          ServerFailure("An error occurred while updating last message."));
    }
  }

  @override
  Future<Map<String, dynamic>?> getLastMessage({
    required String chatId,
  }) async {
    return await _messageService.getLastMessage(
      chatId: chatId,
      chatPath: EndPoints.chats,
    );
  }

  @override
  Future<List<MessageEntity>> getInitialMessages({
    required String chatId,
  }) async {
    try {
      final messages = await _messageService.getInitialMessages(
        chatId: chatId,
        chatPath: EndPoints.chats,
        messagePath: EndPoints.messages,
      );
      return messages;
    } catch (e) {
      throw Exception("Failed to load initial messages: $e");
    }
  }

  @override
  Future<void> updateUnreadMessagesCount({
    required String chatId,
    required String userId,
    bool increment = true,
  }) async {
    await _messageService.updateUnreadMessagesCount(
      chatId: chatId,
      userId: userId,
      chatPath: EndPoints.chats,
      increment: increment,
    );
  }

  @override
  Future<void> resetUnreadMessagesCount({
    required String chatId,
    required String userId,
  }) async {
    await _messageService.resetUnreadMessagesCount(
      chatId: chatId,
      userId: userId,
      chatPath: EndPoints.chats,
    );
  }

  @override
  Future<int> getUnreadMessagesCount({
    required String chatId,
    required String uid,
  }) async {
    return await _messageService.getUnreadMessagesCount(
      chatId: chatId,
      uid: uid,
      chatPath: EndPoints.chats,
    );
  }
}
