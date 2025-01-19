import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../../../core/utils/functions.dart';
import '../../../../../auth/domain/entites/auth_user_entites.dart';
import '../../../../domain/entities/chat_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/services/firebase_auth_service.dart';
import '../../../../domain/entities/message_entity.dart';
import '../../../../domain/repo/comunity_repo.dart';

part 'messages_state.dart';

class MessagesCubit extends Cubit<MessagesState> {
  final MessageRepository messageRepository;
  final FirebaseAuthService firebaseAuthService;
  late final String currentUserId;
  List<MessageEntity> _messages = [];
  StreamSubscription? _messagesSubscription;
  bool _isClosed = false;

  MessagesCubit({
    required this.messageRepository,
    required this.firebaseAuthService,
  }) : super(MessagesInitial()) {
    currentUserId = firebaseAuthService.getCurrentUser()!.uid;
  }

  void loadMessages({required ChatEntity chat}) {
    if (_isClosed) return;
    emit(MessagesLoading());
    try {
      _messagesSubscription?.cancel();

      _messagesSubscription = messageRepository.getMessages(chat: chat).listen(
        (event) {
          if (!isClosed) {
            event.fold((failure) => emit(MessagesError(failure.message)),
                (messages) {
              if (_messages != messages) {
                _messages = messages;
                emit(MessagesLoaded(_messages));
              }
            });
          }
        },
      );
    } catch (e) {
      emit(MessagesError(e.toString()));
      log(e.toString());
    }
  }

  Future<void> sendMessage({
    required MessageEntity messageEntity,
    required ChatEntity chat,
  }) async {
    if (isClosed) return;

    _messages.insert(0, messageEntity);
    emit(MessagesLoaded(List.from(_messages)));

    try {
      final result = await messageRepository.sendMessage(
        chat: chat,
        message: messageEntity,
      );

      result.fold(
        (failure) {
          _messages.remove(messageEntity);
          emit(MessagesError(failure.message));
        },
        (success) {
          emit(MessagesLoaded(List.from(_messages)));
        },
      );
    } catch (e) {
      _messages.remove(messageEntity);
      emit(MessagesError(e.toString()));
      log(e.toString());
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

  @override
  Future<void> close() async {
    _isClosed = true;
    await _messagesSubscription?.cancel();
    await super.close();
  }
}
