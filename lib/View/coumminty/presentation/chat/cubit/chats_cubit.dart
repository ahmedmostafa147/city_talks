import 'dart:async';
import 'dart:developer';

import '../../../domain/entities/chat_entity.dart';
import '../../../domain/repo/comunity_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../auth/domain/entites/auth_user_entites.dart';
import '../../../../../core/services/firebase_auth_service.dart';
import 'package:meta/meta.dart';

part 'chats_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository chatRepository;
  final FirebaseAuthService firebaseAuthService;
  late final String currentUserId;
  StreamSubscription? _usersStreamSubscription;
  List<AuthUserEntites> cachedChatUsers = [];
  bool _isClosed = false;

  ChatCubit({
    required this.chatRepository,
    required this.firebaseAuthService,
  }) : super(ChatInitial()) {
    currentUserId = firebaseAuthService.getCurrentUser()!.uid;
  }

  // تحميل مستخدم معين
  Future<AuthUserEntites> loadUser(String userId) async {
    emit(UserLoading());

    final user = await chatRepository.loadUser(uid: userId);
    return user.fold(
      (failure) {
        emit(UserError(failure.message));
        throw failure;
      },
      (user) {
        emit(UserLoaded(user));
        return user;
      },
    );
  }

  // تحميل المستخدمين الذين ليس لديهم محادثات
  Future<void> loadUsersWithoutChat() async {
    if (_isClosed) return;
    emit(UsersLoading());
    _usersStreamSubscription?.cancel();

    final users = await chatRepository.loadUsersWithoutChat(
      currentUserId: currentUserId,
    );

    users.fold(
      (failure) {
        log("Failure in Cubit: ${failure.message}");
        emit(UsersError(failure.message));
      },
      (users) {
        if (state != UsersLoaded(users)) {
          emit(UsersLoaded(users));
        }
      },
    );
    log("Users in Cubit: $users");
  }

  // تحميل المحادثات
  Future<void> streamChatUsers() async {
    emit(LoadingChatUsers());

    _usersStreamSubscription = chatRepository
        .streamChatUsers(
      uid: currentUserId,
    )
        .listen(
      (event) {
        if (_isClosed) return;

        event.fold(
          (failure) => emit(ChatUsersError(failure.message)),
          (chat) async {
            // تحميل بيانات المستخدمين للمحادثات
            final users = await Future.wait(
              chat.map((chatEntity) async {
                final otherUserId = chatEntity.participants.firstWhere(
                  (element) => element != currentUserId,
                );
                return await loadUser(otherUserId);
              }),
            );

            cachedChatUsers = users;
            emit(ChatUsersLoaded(chat));
          },
        );
      },
    );
  }

  // إغلاق الكيوبت
  @override
  Future<void> close() {
    _isClosed = true;
    _usersStreamSubscription?.cancel();
    return super.close();
  }
}