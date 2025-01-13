import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/services/firebase_auth_service.dart';

import '../../../data/model/message_model.dart';
import '../../../domain/entities/message_entity.dart';
import '../../../domain/repo/comunity_repo.dart';

part 'messages_state.dart';

class MessagesCubit extends Cubit<MessagesState> {
  final MessageRepository messageRepository;
  final FirebaseAuthService firebaseAuthService;
  late final String chatRoomId;
  late final String currentUserId;
  StreamSubscription? _messagesSubscription;
  final List<MessageEntity> _pendingMessages = [];
  final ScrollController scrollController = ScrollController();
  MessagesCubit({
    required this.messageRepository,
    required String receiverId,
    required this.firebaseAuthService,
  }) : super(MessagesInitial()) {
    currentUserId = firebaseAuthService.getCurrentUser()!.uid;
    chatRoomId = messageRepository.getChatRoomId(currentUserId, receiverId);
    _loadInitialMessages();
    _subscribeToMessages();
  }

  Future<void> _loadInitialMessages() async {
    emit(MessagesLoading());
    try {
      final messages = await messageRepository
          .getInitialMessages(chatId: chatRoomId)
          .timeout(Duration(seconds: 10));
      emit(MessagesLoaded(messages));
    } on TimeoutException catch (e, stackTrace) {
      log("Timeout in _loadInitialMessages: $e", stackTrace: stackTrace);
      emit(MessagesError("Request timed out while loading initial messages."));
    } catch (e, stackTrace) {
      log("Error in _loadInitialMessages: $e", stackTrace: stackTrace);
      emit(MessagesError("Failed to load initial messages: $e"));
    }
  }

  Future<void> markMessagesAsRead() async {
    if (isClosed) return; // إذا كان الـ Cubit مغلقًا، لا تفعل شيئًا

    try {
      await messageRepository.resetUnreadMessagesCount(
        chatId: chatRoomId,
        userId: currentUserId,
      );

      final currentState = state as MessagesLoaded;
      final updatedMessages = currentState.messages.map((message) {
        if (message.receiverId == currentUserId) {
          message.status = MessageStatus.read;
        }
        return message;
      }).toList();

      emit(MessagesLoaded(updatedMessages));
    } catch (e, stackTrace) {
      log("Error in markMessagesAsRead: $e", stackTrace: stackTrace);
    }
  }

  void _subscribeToMessages() {
    _messagesSubscription?.cancel();
    _messagesSubscription = messageRepository
        .getMessages(chatId: chatRoomId)
        .asyncMap((result) async {
      await Future.delayed(Duration(milliseconds: 300));
      return result;
    }).listen(
      (result) {
        if (!isClosed) {
          result.fold(
            (failure) => emit(MessagesError(failure.message)),
            (messages) => emit(MessagesLoaded(messages)),
          );
        }
      },
      onError: (error, stackTrace) {
        if (!isClosed) {
          log("Error in _subscribeToMessages: $error", stackTrace: stackTrace);
          emit(MessagesError("Failed to load messages: $error"));
        }
      },
    );
  }

  Future<void> loadMessages() async {
    emit(MessagesLoading());

    await markMessagesAsRead();

    try {
      _messagesSubscription =
          messageRepository.getMessages(chatId: chatRoomId).listen(
        (result) {
          if (!isClosed) {
            result.fold(
              (failure) => emit(MessagesError(failure.message)),
              (messages) => emit(MessagesLoaded(messages)),
            );
          }
        },
        onError: (error) {
          if (!isClosed) {
            emit(MessagesError("Failed to load messages: $error"));
          }
        },
      );
    } catch (e) {
      if (!isClosed) {
        emit(MessagesError("Failed to load messages: $e"));
      }
    }
  }

  Future<void> sendMessage({
    required String content,
    required String receiverId,
  }) async {
    if (isClosed) return;

    final now = DateTime.now();
    final message = MessageModel(
      id: now.millisecondsSinceEpoch.toString(),
      content: content,
      senderId: currentUserId,
      receiverId: receiverId,
      timestamp: now,
      isRead: false,
      type: MessageType.text,

      status: MessageStatus.sending, // حالة الرسالة بتكون sending في البداية
    );

    _pendingMessages.add(message);
    if (!isClosed) {
      emit(MessagesLoaded(
          [..._pendingMessages, ...(state as MessagesLoaded).messages]));
    }

    try {
      await messageRepository.sendMessage(
        chatId: chatRoomId,
        currentUserId: currentUserId,
        message: message,
        userId2: receiverId,
      );

      // تحديث حالة الرسالة لـ sent بعد الإرسال
      message.status = MessageStatus.sent;

      await messageRepository.updateLastMessage(
        currentUserId: currentUserId,
        receiverId: receiverId,
        message: message,
      );

      await messageRepository.updateUnreadMessagesCount(
        chatId: chatRoomId,
        userId: receiverId,
        increment: true,
        message: message,
      );

      _pendingMessages.remove(message);
      if (!isClosed) {
        emit(MessagesLoaded(
            [..._pendingMessages, ...(state as MessagesLoaded).messages]));
      }
    } catch (e, stackTrace) {
      _pendingMessages.remove(message);
      message.status = MessageStatus.failed;
      if (!isClosed) {
        emit(MessagesLoaded(
            [..._pendingMessages, ...(state as MessagesLoaded).messages]));
      }
    }
  }

  @override
  Future<void> close() async {
    await _messagesSubscription?.cancel();
    scrollController.dispose();
    await super.close();
  }
}
