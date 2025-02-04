import 'dart:async';
import 'dart:developer';

import '../../../../../../core/utils/functions.dart';
import '../../../../../auth/domain/entites/auth_user_entites.dart';
import '../../../../data/model/message_model.dart';
import '../../../../data/source/message_local_data_source.dart';
import '../../../../domain/entities/chat_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/services/firebase_auth_service.dart';
import '../../../../domain/entities/message_entity.dart';
import '../../../../domain/repo/comunity_repo.dart';

part 'messages_state.dart';

class MessagesCubit extends Cubit<MessagesState> {
  final IMessageRepository iMessageRepository;
  final FirebaseAuthService firebaseAuthService;
  final MessageLocalDataSource localDataSource;

  late final String currentUserId;
  List<MessageEntity> _messages = [];
  StreamSubscription? _messagesSubscription;
  bool _isClosed = false;

  MessagesCubit({
    required this.iMessageRepository,
    required this.firebaseAuthService,
    required this.localDataSource,
  }) : super(MessagesInitial()) {
    currentUserId = firebaseAuthService.getCurrentUser()!.uid;
  }

  void loadMessages({required ChatEntity chat}) {
    if (_isClosed) return;
    emit(MessagesLoading());
    try {
      // 1. تحميل الرسائل المحلية أولاً
      final localMessages = localDataSource.getMessages(chat.chatId);
      if (localMessages.isNotEmpty) {
        _messages = localMessages.map((model) => model.toEntity()).toList();
        emit(MessagesLoaded(_messages));
      }

      // 2. الاشتراك في الرسائل القادمة من الخادم
      _messagesSubscription?.cancel();
      _messagesSubscription = iMessageRepository.getMessages(chat: chat).listen(
        (event) {
          if (!isClosed) {
            event.fold((failure) {
              log('Error in loadMessages: ${failure.message}');
              emit(MessagesError(failure.message));
            }, (messages) {
              if (_messages != messages) {
                _messages = messages;

                // 3. حفظ الرسائل الجديدة محليًا
                for (final message in messages) {
                  localDataSource.saveMessage(MessageModel.fromEntity(message));
                }

                log('Messages loaded successfully: ${messages.length} messages');
                emit(MessagesLoaded(_messages));
              }
            });
          }
        },
      );
    } catch (e) {
      log('Error in loadMessages: $e');
      emit(MessagesError(e.toString()));
    }
  }

  Future<void> sendMessage({
    required MessageEntity messageEntity,
    required ChatEntity chat,
  }) async {
    if (isClosed) return;

    // 1. إضافة الرسالة إلى القائمة المحلية
    _messages.insert(0, messageEntity);
    emit(MessagesLoaded(List.from(_messages)));

    // 2. حفظ الرسالة محليًا
    final messageModel = MessageModel.fromEntity(messageEntity);
    await localDataSource.saveMessage(messageModel);

    try {
      // 3. إرسال الرسالة إلى الخادم
      final result = await iMessageRepository.sendMessage(
        chat: chat,
        message: messageEntity,
      );

      result.fold(
        (failure) {
          _messages.remove(messageEntity);
          log('Error in sendMessage: ${failure.message}');
          emit(MessagesError(failure.message));
        },
        (success) {
          final updatedMessage =
              messageEntity.copyWith(status: MessageStatus.sent);
          _messages[0] = updatedMessage;

          // 4. تحديث الرسالة المحلية بعد الإرسال الناجح
          localDataSource.saveMessage(MessageModel.fromEntity(updatedMessage));

          log('Message sent successfully: ${messageEntity.content}');
          emit(MessagesLoaded(List.from(_messages)));
        },
      );
    } catch (e) {
      _messages.remove(messageEntity);
      final failedMessage =
          messageEntity.copyWith(status: MessageStatus.failed);
      _messages.insert(0, failedMessage);

      // 5. حفظ الرسالة الفاشلة محليًا
      localDataSource.saveMessage(MessageModel.fromEntity(failedMessage));

      log('Error in sendMessage: $e');
      emit(MessagesError(e.toString()));
    }
  }

  Future<void> sendTextMessage(
      String messageContent, AuthUserEntites user) async {
    if (messageContent.isEmpty) return;

    final chatId = createChatId(currentUserId, user.uId);

    final messageEntity = MessageEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: messageContent,
      senderId: currentUserId,
      receiverId: user.uId,
      chatId: chatId,
      isRead: false,
      timestamp: DateTime.now(),
      type: MessageType.text,
      status: MessageStatus.sending,
    );

    final chatEntity = ChatEntity(
      chatId: chatId,
      participants: [currentUserId, user.uId],
      createdAt: DateTime.now(),
      lastMessage: messageEntity,
    );

    await sendMessage(messageEntity: messageEntity, chat: chatEntity);
  }

  Future<void> markAsRead(String messageId) async {
    try {
      await iMessageRepository.markAsRead(messageId);
      log('Message marked as read: $messageId');

      // تحديث حالة الرسالة في القائمة المحلية
      final messageIndex = _messages.indexWhere((msg) => msg.id == messageId);
      if (messageIndex != -1) {
        final updatedMessage = _messages[messageIndex].copyWith(
          status: MessageStatus.read,
          isRead: true,
        );
        _messages[messageIndex] = updatedMessage;
        emit(MessagesLoaded(List.from(_messages)));
      }
    } catch (e) {
      log('Error in markAsRead: $e');
      emit(MessagesError('Failed to mark message as read.'));
    }
  }

  Future<void> loadUnreadMessagesCount(String chatId) async {
    try {
      final result = await iMessageRepository.getUnreadMessagesCount(
        chatId,
        currentUserId,
      );

      // تأكد أن الـ Cubit مش closed قبل ما تعمل emit
      if (!isClosed) {
        result.fold(
          (failure) {
            log('Error in loadUnreadMessagesCount: ${failure.message}');
            emit(MessagesError(failure.message));
          },
          (count) {
            log('Unread messages count loaded: $count');
            emit(UnreadMessagesCountLoaded(count));
          },
        );
      }
    } catch (e) {
      if (!isClosed) {
        log('Error in loadUnreadMessagesCount: $e');
        emit(MessagesError('Failed to load unread messages count.'));
      }
    }
  }

  Future<void> markMessagesAsRead(String chatId) async {
    try {
      final result = await iMessageRepository.markMessagesAsRead(
        chatId,
        currentUserId,
      );

      result.fold(
        (failure) {
          log('Error in markMessagesAsRead: ${failure.message}');
          emit(MessagesError(failure.message));
        },
        (_) {
          log('Messages marked as read for chat: $chatId');
          emit(MessagesMarkedAsRead());
        },
      );
    } catch (e) {
      log('Error in markMessagesAsRead: $e');
      emit(MessagesError('Failed to mark messages as read.'));
    }
  }

  @override
  Future<void> close() async {
    _isClosed = true;
    await _messagesSubscription?.cancel();
    await super.close();
  }
}
