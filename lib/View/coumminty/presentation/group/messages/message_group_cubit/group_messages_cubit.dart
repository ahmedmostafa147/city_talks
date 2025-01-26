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
      final result = await iGroupMessagesRepository.createGroupMessage(
        groupMessage: messageEntity,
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
        status: MessageGroupStatus.sent);

    await sendGroupMessage(messageEntity: messageEntity, groupId: groupId);
  }

  @override
  Future<void> close() async {
    _isClosed = true;
    await _messagesSubscription?.cancel();
    await super.close();
  }
}
