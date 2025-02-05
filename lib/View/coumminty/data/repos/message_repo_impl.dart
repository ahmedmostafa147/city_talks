import 'dart:developer';

import 'package:city_talks/View/coumminty/domain/entities/chat_entity.dart';
import 'package:city_talks/View/coumminty/domain/entities/message_entity.dart';
import 'package:city_talks/core/error/exceptions.dart';
import 'package:city_talks/core/error/failures.dart';
import 'package:city_talks/core/services/database_service/chat_service.dart';
import 'package:city_talks/core/services/database_service/message_service.dart';
import 'package:city_talks/core/utils/functions.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/backend/endpoints.dart';
import '../../domain/repo/comunity_repo.dart';
import '../model/message_model.dart';
import '../source/message_local_data_source.dart';

class MessageRepoImpl implements IMessageRepository {
  final MessageService _messageService;
  final ChatService _chatService;
  final MessageLocalDataSource _localDataSource;

  MessageRepoImpl(
    this._messageService,
    this._chatService,
    this._localDataSource,
  );

  @override
  Future<Either<Failure, void>> sendMessage({
    required ChatEntity chat,
    required MessageEntity message,
  }) async {
    try {
      // تحويل Entity إلى Model
      final messageModel = MessageModel.fromEntity(message);

      // حفظ محلي بحالة "sending"
      final sendingModel = messageModel.copyWith(status: MessageStatus.sending);
      await _localDataSource.saveMessage(sendingModel);

      // إنشاء الدردشة إذا لم تكن موجودة
      final chatId = createChatId(message.senderId, message.receiverId);
      await _chatService.createChatIfNotExists(
        chatId: chatId,
        chatPath: EndPoints.chats,
        participants: [message.senderId, message.receiverId],
      );

      // إرسال إلى الخادم
      await _messageService.sendMessage(
        chatId: chatId,
        message: messageModel,
        chatPath: EndPoints.chats,
        messagePath: EndPoints.messages,
      );

      // تحديث الحالة محليًا إلى "sent"
      final sentModel = messageModel.copyWith(status: MessageStatus.sent);
      await _localDataSource.saveMessage(sentModel);

      return right(null);
    } on CustomException catch (e) {
      // في حالة الفشل، تحديث الحالة إلى "failed"
      final failedModel = MessageModel.fromEntity(
        message.copyWith(status: MessageStatus.failed),
      );
      await _localDataSource.saveMessage(failedModel);
      return left(ServerFailure(e.message));
    } catch (e, stackTrace) {
      log("Unexpected error: $e", stackTrace: stackTrace);
      return left(ServerFailure("An unexpected error occurred."));
    }
  }

  @override
  Stream<Either<Failure, List<MessageEntity>>> getMessages({
    required ChatEntity chat,
  }) async* {
    try {
      // جلب الرسائل المحلية أولًا
      final localMessages = _localDataSource.getMessages(chat.chatId);
      if (localMessages.isNotEmpty) {
        yield Right(localMessages.map((model) => model.toEntity()).toList());
      }

      // الاشتراك في تدفق الرسائل من الخادم
      final remoteStream = _messageService.streamMessages(
        chatId: chat.chatId,
        chatPath: EndPoints.chats,
        messagePath: EndPoints.messages,
      );

      await for (final remoteEntities in remoteStream) {
        // تحويل كل MessageEntity إلى MessageModel
        final messageModels = remoteEntities.map((entity) {
          return MessageModel.fromEntity(entity);
        }).toList();

        // حفظ النماذج محليًا
        for (final model in messageModels) {
          await _localDataSource.saveMessage(model);
        }

        // إصدار القائمة ك MessageEntity
        yield Right(messageModels.map((model) => model.toEntity()).toList());
      }
    } catch (e) {
      yield Left(ServerFailure(e.toString()));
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
    String chatId,
    String userId,
  ) async {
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
    String chatId,
    String userId,
  ) async {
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
