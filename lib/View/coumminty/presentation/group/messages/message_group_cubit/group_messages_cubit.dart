import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../../core/services/firebase_auth_service.dart';
import '../../../../domain/entities/group_message_entity.dart';
import '../../../../domain/repo/group_repo.dart';

part 'group_messages_state.dart';

class GroupMessagesCubit extends Cubit<GroupMessagesState> {
  final IGroupMessageRepository iGroupMessagesRepository;
  final FirebaseAuthService firebaseAuthService;
  late final String currentUserId;
  StreamSubscription? _messagesSubscription;
  List<GroupMessageEntity> _messages = [];
  bool _isClosed = false;

  GroupMessagesCubit({
    required this.iGroupMessagesRepository,
    required this.firebaseAuthService,
  }) : super(GroupMessagesInitial()) {
    currentUserId = firebaseAuthService.getCurrentUser()!.uid;
  }

  void getGroupMessages(String groupId) {
    if (_isClosed) return;
    emit(GroupMessagesLoading());
    _messagesSubscription?.cancel();

    _messagesSubscription = iGroupMessagesRepository
        .getGroupMessages(groupId: groupId)
        .listen((event) {
      if (_isClosed) return;
      event.fold(
        (failure) => emit(GroupMessagesError(failure.message)),
        (messages) {
          if (_messages != messages) {
            _messages = messages;
            emit(GroupMessagesLoaded(_messages));
          }
        },
      );
    });
  }

  Future<void> sendGroupMessage({
    required GroupMessageEntity messageEntity,
    required String groupId,
  }) async {
    if (isClosed) return;

    _messages.insert(0, messageEntity);
    emit(GroupMessagesLoaded(List.from(_messages)));

    try {
      final result = await iGroupMessagesRepository.sendGroupMessage(
        groupId: groupId,
        message: messageEntity,
      );

      result.fold(
        (failure) {
          _messages.remove(messageEntity);
          emit(GroupMessagesError(failure.message));
        },
        (success) {
          // تحديث حالة الرسالة إلى "sent" بعد الإرسال الناجح
          final updatedMessage =
              messageEntity.copyWith(status: MessageGroupStatus.sent);
          _messages[0] = updatedMessage;
          emit(GroupMessagesLoaded(List.from(_messages)));
        },
      );
    } catch (e) {
      _messages.remove(messageEntity);
      emit(GroupMessagesError(e.toString()));
      log(e.toString());
    }
  }

  Future<void> sendTextMessage(String messageContent, String groupId) async {
    if (messageContent.isEmpty) return;

    final messageEntity = GroupMessageEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      groupId: groupId,
      content: messageContent,
      senderId: currentUserId,
      timestamp: DateTime.now(),
      status: MessageGroupStatus.sending,
    );

    await sendGroupMessage(messageEntity: messageEntity, groupId: groupId);
  }

  Future<void> markAsDelivered(String messageId, String groupId) async {
    try {
      await iGroupMessagesRepository.markAsDelivered(messageId, groupId);
      log('Message marked as delivered: $messageId');

      // تحديث حالة الرسالة في القائمة المحلية
      final messageIndex = _messages.indexWhere((msg) => msg.id == messageId);
      if (messageIndex != -1) {
        final updatedMessage = _messages[messageIndex].copyWith(
          status: MessageGroupStatus.delivered,
        );
        _messages[messageIndex] = updatedMessage;
        emit(GroupMessagesLoaded(List.from(_messages)));
      }
    } catch (e) {
      log('Error in markAsDelivered: $e');
      emit(GroupMessagesError('Failed to mark message as delivered.'));
    }
  }

  Future<void> markAsRead(String messageId, String groupId) async {
    try {
      await iGroupMessagesRepository.markAsRead(messageId, groupId);
      log('Message marked as read: $messageId');

      // تحديث حالة الرسالة في القائمة المحلية
      final messageIndex = _messages.indexWhere((msg) => msg.id == messageId);
      if (messageIndex != -1) {
        final updatedMessage = _messages[messageIndex].copyWith(
          status: MessageGroupStatus.read,
        );
        _messages[messageIndex] = updatedMessage;
        emit(GroupMessagesLoaded(List.from(_messages)));
      }
    } catch (e) {
      log('Error in markAsRead: $e');
      emit(GroupMessagesError('Failed to mark message as read.'));
    }
  }

  Future<void> loadUnreadMessagesCount(String groupId) async {
    try {
      final result = await iGroupMessagesRepository.getUnreadMessagesCount(
        groupId,
        currentUserId,
      );

      if (!isClosed) {
        result.fold(
          (failure) {
            log('Error in loadUnreadMessagesCount: ${failure.message}');
            emit(GroupMessagesError(failure.message));
          },
          (count) {
            log('Unread messages count loaded: $count');
            emit(GroupUnreadMessagesCountLoaded(count));
          },
        );
      }
    } catch (e) {
      if (!isClosed) {
        log('Error in loadUnreadMessagesCount: $e');
        emit(GroupMessagesError('Failed to load unread messages count.'));
      }
    }
  }

  Future<void> markMessagesAsRead(String groupId) async {
    try {
      final result = await iGroupMessagesRepository.markMessagesAsRead(
        groupId,
        currentUserId,
      );

      result.fold(
        (failure) {
          log('Error in markMessagesAsRead: ${failure.message}');
          emit(GroupMessagesError(failure.message));
        },
        (_) {
          log('Messages marked as read for group: $groupId');
          emit(GroupMessagesMarkedAsRead());
        },
      );
    } catch (e) {
      log('Error in markMessagesAsRead: $e');
      emit(GroupMessagesError('Failed to mark messages as read.'));
    }
  }

  @override
  Future<void> close() async {
    _isClosed = true;
    await _messagesSubscription?.cancel();
    await super.close();
  }
}
