import 'dart:developer';

import 'package:city_talks/core/error/exceptions.dart';

import '../../domain/entities/chat_entity.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/backend/endpoints.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/services/database_service/chat_service.dart';
import '../../../../core/services/database_service/message_service.dart';
import '../../../../core/utils/functions.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repo/comunity_repo.dart';
import '../model/message_model.dart';

class MessageRepoImpl implements IMessageRepository {
  final MessageService _messageService;
  final ChatService _chatService;

  MessageRepoImpl(this._messageService, this._chatService);

  @override
  Future<Either<Failure, void>> sendMessage({
    required ChatEntity chat,
    required MessageEntity message,
  }) async {
    try {
      final sendMessages = MessageModel.fromEntity(message);

      final chatId = createChatId(message.senderId, message.receiverId);

      await _chatService.createChatIfNotExists(
        chatId: chatId,
        chatPath: EndPoints.chats,
        participants: [message.senderId, message.receiverId],
      );

      await _messageService.sendMessage(
        chatId: chatId,
        message: sendMessages,
        chatPath: EndPoints.chats,
        messagePath: EndPoints.messages,
      );

      log('Message sent successfully: ${message.content}');
      return right(null);
    } on CustomException catch (e) {
      log("CustomException in sendMessage: ${e.message}");
      return left(ServerFailure(e.message));
    } catch (e, stackTrace) {
      log("Unexpected error in sendMessage: $e", stackTrace: stackTrace);
      return left(ServerFailure("An unexpected error occurred."));
    }
  }

  @override
  Stream<Either<Failure, List<MessageEntity>>> getMessages({
    required ChatEntity chat,
  }) async* {
    try {
      final messagesStream = _messageService.streamMessages(
        chatId: chat.chatId,
        chatPath: EndPoints.chats,
        messagePath: EndPoints.messages,
      );

      yield* messagesStream.map(
        (messages) {
          log('Messages retrieved successfully: ${messages.length} messages');
          return right(messages.map((message) {
            return message;
          }).toList());
        },
      );
    } catch (e) {
      log('Error in getMessages: $e');
      yield left(ServerFailure("An error occurred while fetching messages."));
    }
  }

  @override
  Future<Either<Failure, void>> markAsDelivered(String messageId) async {
    try {
      await _messageService.markAsDelivered(messageId);
      log('Message marked as delivered: $messageId');
      return right(null);
    } catch (e) {
      log('Error in markAsDelivered: $e');
      return left(ServerFailure('Failed to mark message as delivered.'));
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead(String messageId) async {
    try {
      await _messageService.markAsRead(messageId);
      log('Message marked as read: $messageId');
      return right(null);
    } catch (e) {
      log('Error in markAsRead: $e');
      return left(ServerFailure('Failed to mark message as read.'));
    }
  }

  @override
  Future<Either<Failure, int>> getUnreadMessagesCount(
      String chatId, String userId) async {
    try {
      final count =
          await _messageService.getUnreadMessagesCount(chatId, userId);
      log('Unread messages count: $count');
      return right(count);
    } on CustomException catch (e) {
      log("CustomException in getUnreadMessagesCount: ${e.message}");
      return left(ServerFailure(e.message));
    } catch (e) {
      log("Unexpected error in getUnreadMessagesCount: $e");
      return left(ServerFailure('Failed to get unread messages count.'));
    }
  }

  @override
  Future<Either<Failure, void>> markMessagesAsRead(
      String chatId, String userId) async {
    try {
      await _messageService.markMessagesAsRead(chatId, userId);
      log('Messages marked as read for chat: $chatId');
      return right(null);
    } on CustomException catch (e) {
      log("CustomException in markMessagesAsRead: ${e.message}");
      return left(ServerFailure(e.message));
    } catch (e) {
      log("Unexpected error in markMessagesAsRead: $e");
      return left(ServerFailure('Failed to mark messages as read.'));
    }
  }
}
