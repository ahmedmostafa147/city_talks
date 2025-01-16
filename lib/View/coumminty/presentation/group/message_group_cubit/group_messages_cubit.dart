import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../domain/entities/group_message_entity.dart';
import '../../../domain/repo/group_repo.dart';

part 'group_messages_state.dart';

class GroupMessagesCubit extends Cubit<GroupMessagesState> {
  final GroupMessageRepo groupMessages;
  final FirebaseAuthService firebaseAuthService;
  late final String currentUserId;
  StreamSubscription? _messagesSubscription;
  List<GroupMessageEntity> _messages = [];
  bool _isClosed = false;

  GroupMessagesCubit({
    required this.groupMessages,
    required this.firebaseAuthService,
  }) : super(GroupMessagesInitial()) {
    currentUserId = firebaseAuthService.getCurrentUser()!.uid;
  }

  void getGroupMessages(String groupId) {
    if (_isClosed) return;
    emit(GroupMessagesLoading());
    _messagesSubscription?.cancel();

    _messagesSubscription =
        groupMessages.getGroupMessages(groupId: groupId).listen((event) {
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

  Future<void> createGroupMessage(GroupMessageEntity message) async {
    if (_isClosed) return;

    _messages.insert(0, message);
    emit(GroupMessagesLoaded(List.from(_messages)));

    final result =
        await groupMessages.createGroupMessage(groupMessage: message);

    if (_isClosed) return;

    result.fold(
      (failure) {
        _messages.removeWhere((m) => m.id == message.id);
        emit(GroupMessagesLoaded(List.from(_messages)));
        emit(GroupMessagesError(failure.message));
      },
      (_) {},
    );
  }

  @override
  Future<void> close() async {
    _isClosed = true;
    await _messagesSubscription?.cancel();
    return super.close();
  }
}
