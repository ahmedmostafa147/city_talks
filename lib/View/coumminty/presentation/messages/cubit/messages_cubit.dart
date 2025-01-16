import 'dart:async';
import 'dart:developer';

import 'package:city_talks/View/coumminty/domain/entities/chat_entity.dart';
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
  }

  Future<void> sendMessage(
      {required MessageEntity messageEntity, required ChatEntity chat}) async {
    if (isClosed) return;

    _messages.insert(0, messageEntity);

    emit(MessagesLoaded(List.from(_messages)));

    final result =
        await messageRepository.sendMessage(chat: chat, message: messageEntity);

    result.fold(
      (failure) {
        _messages.remove(messageEntity);
        emit(MessagesError(failure.message));
      },
      (r) {
        emit(MessagesLoaded(List.from(_messages)));
      },
    );
  }

  @override
  Future<void> close() async {
    _isClosed = true;
    await _messagesSubscription?.cancel();
    await super.close();
  }
}
