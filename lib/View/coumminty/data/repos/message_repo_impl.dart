import 'dart:developer';

import 'package:city_talks/View/coumminty/domain/entities/chat_entity.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/backend/endpoints.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/services/database_service/chat_service.dart';
import '../../../../core/services/database_service/message_service.dart';
import '../../../../core/utils/functions.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repo/comunity_repo.dart';
import '../model/message_model.dart';

class MessageRepoImpl extends MessageRepository {
  final MessageService _messageService;
  final ChatService _chatService;

  MessageRepoImpl(this._messageService, this._chatService);

  @override
  Future<Either<Failure, void>> sendMessage({
    required ChatEntity chat,
    required MessageEntity message,
  }) async {
    try {
      MessageModel sendMessages = MessageModel.fromEntity(message);

      await _chatService.createChatIfNotExists(
        chatId: createChatId(message.senderId, message.receiverId),
        chatPath: EndPoints.chats,
        participants: [message.senderId, message.receiverId],
      );

      await _messageService.sendMessage(
        chatId: chat.chatId,
        message: sendMessages,
        chatPath: EndPoints.chats,
        messagePath: EndPoints.messages,
      );

      return right(null);
    } catch (e) {
      log("Error in sendMessage: $e");
      return left(ServerFailure("An error occurred while sending message."));
    }
  }

  @override
  Stream<Either<Failure, List<MessageEntity>>> getMessages(
      {required ChatEntity chat}) async* {
    try {
      final messagesStream = _messageService.streamMessages(
        chatId: chat.chatId,
        chatPath: EndPoints.chats,
        messagePath: EndPoints.messages,
      );

      yield* messagesStream.map(
        (messages) => right(messages.map((message) {
          return message;
        }).toList()),
      );
      log('Messages retrieved successfully from repo $messagesStream');
    } catch (e) {
      yield left(ServerFailure("An error occurred while fetching messages."));
    }
  }
}
