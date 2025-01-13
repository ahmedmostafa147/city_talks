import 'dart:async';
import 'dart:developer';

import 'package:city_talks/View/coumminty/domain/repo/comunity_repo.dart';

import '../../../data/repos/chat_repo_impl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../auth/domain/entites/auth_user_entites.dart';
import '../../../../../core/services/firebase_auth_service.dart';
import 'package:meta/meta.dart';

part 'chats_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository chatRepository;
  final MessageRepository messageRepository;
  final FirebaseAuthService firebaseAuthService;
  late final String currentUserId;
  StreamSubscription? _usersStreamSubscription;
  List<AuthUserEntites> cachedChatUsers = [];
  ChatCubit(
    this.messageRepository,
    this.chatRepository,
    this.firebaseAuthService,
  ) : super(ChatInitial()) {
    currentUserId = firebaseAuthService.getCurrentUser()!.uid;

    _subscribeToChatUsers();
  }

  void _loadCachedData() async {
    final cachedUsers = await chatRepository.getCachedUsers();
    if (cachedUsers.isNotEmpty) {
      emit(ChatUsersLoaded(cachedUsers));
    }
  }

  void _subscribeToChatUsers() {
    _usersStreamSubscription?.cancel();
    _usersStreamSubscription =
        chatRepository.streamChatUsers(uid: currentUserId).listen(
      (result) {
        if (!isClosed) {
          result.fold(
            (failure) => emit(ChatUsersError(failure.message)),
            (users) async {
              final usersWithLastMessage = await Future.wait(
                users.map((user) async {
                  final chatId =
                      messageRepository.getChatRoomId(currentUserId, user.uId);

                  final lastMessage =
                      await messageRepository.getLastMessage(chatId: chatId);

                  final unreadCount =
                      await messageRepository.getUnreadMessagesCount(
                    chatId: chatId,
                    uid: currentUserId,
                  );

                  return user.copyWith(
                    lastMessage: lastMessage,
                    unreadCounter: unreadCount,
                  );
                }).toList(),
              );

              cachedChatUsers = usersWithLastMessage;
              emit(ChatUsersLoaded(usersWithLastMessage));
            },
          );
        }
      },
      onError: (error) {
        if (!isClosed) {
          emit(ChatUsersError("Failed to load chat users: $error"));
        }
      },
    );
  }

  Future<void> loadUser() async {
    emit(UserLoading());

    final user = await chatRepository.loadUser(uid: currentUserId);
    user.fold(
      (failure) => emit(UserError(failure.message)),
      (user) => emit(UserLoaded(user)),
    );
  }

  Future loadUsersWithoutChat() async {
    _usersStreamSubscription?.cancel();
    emit(UsersLoading());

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

  Future<void> streamChatUsers() async {
    emit(LoadingChatUsers());

    try {
      final currentUserId = firebaseAuthService.getCurrentUser()!.uid;

      final usersStream = chatRepository.streamChatUsers(uid: currentUserId);

      await for (final usersEither in usersStream) {
        if (isClosed) return;

        usersEither.fold(
          (failure) {
            if (!isClosed) {
              emit(ChatUsersError(failure.message));
            }
          },
          (users) async {
            if (isClosed) return;

            final usersWithLastMessage = await Future.wait(
              users.map((user) async {
                final chatId =
                    messageRepository.getChatRoomId(currentUserId, user.uId);

                final lastMessage =
                    await messageRepository.getLastMessage(chatId: chatId);

                final unreadCount =
                    await messageRepository.getUnreadMessagesCount(
                  chatId: chatId,
                  uid: currentUserId,
                );

                return user.copyWith(
                  lastMessage: lastMessage,
                  unreadCounter: unreadCount,
                );
              }).toList(),
            );

            if (!isClosed) {
              emit(ChatUsersLoaded(usersWithLastMessage));
            }
          },
        );
      }
    } catch (e) {
      if (!isClosed) {
        emit(ChatUsersError("Failed to load chat users: $e"));
      }
    }
  }

  @override
  Future<void> close() {
    _usersStreamSubscription?.cancel();
    return super.close();
  }
}
