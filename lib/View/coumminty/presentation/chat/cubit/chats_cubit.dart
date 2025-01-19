import 'dart:async';
import 'dart:developer';

import 'package:city_talks/core/error/exceptions.dart';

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

  Future<AuthUserEntites> loadUser(String userId) async {
    emit(UserLoading());
    try {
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
    } catch (e) {
      log(e.toString());
      throw CustomException(message: e.toString());
    }
  }

  Future<void> loadUsersWithoutChat() async {
    if (_isClosed) return;
    emit(UsersLoading());
    _usersStreamSubscription?.cancel();
    try {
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
    } catch (e) {
      emit(UsersError(e.toString()));
      log(e.toString());
    }
  }

  // تحميل المحادثات
  Future<void> streamChatUsers() async {
    emit(LoadingChatUsers());
    try {
      _usersStreamSubscription?.cancel();
      _usersStreamSubscription =
          chatRepository.streamChatUsers(uid: currentUserId).listen(
        (event) {
          if (_isClosed) return;

          event.fold(
            (failure) {
              log('Chat users stream error: ${failure.message}');
              emit(ChatUsersError(failure.message));
            },
            (chats) async {
              try {
                final users = await Future.wait(
                  chats.map((chatEntity) async {
                    final otherUserId = chatEntity.participants.firstWhere(
                      (element) => element != currentUserId,
                      orElse: () => '',
                    );
                    if (otherUserId.isEmpty) {
                      log('Warning: No other user found in chat ${chatEntity.chatId}');
                      return null;
                    }
                    return await loadUser(otherUserId);
                  }),
                );

                cachedChatUsers = users.whereType<AuthUserEntites>().toList();
                emit(ChatUsersLoaded(chats));
              } catch (e) {
                log('Error loading user data: $e');
                emit(ChatUsersError('Error loading user data: $e'));
              }
            },
          );
        },
        onError: (error) {
          log('Chat users stream error: $error');
          emit(ChatUsersError(error.toString()));
        },
      );
    } catch (e) {
      log('Error in streamChatUsers: $e');
      emit(ChatUsersError(e.toString()));
    }
  }

  
  @override
  Future<void> close() {
    _isClosed = true;
    _usersStreamSubscription?.cancel();
    return super.close();
  }
}
