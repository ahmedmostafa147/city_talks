import 'dart:async';
import 'dart:developer';

import 'package:city_talks/View/coumminty/data/source/chat_local_data_source.dart';
import 'package:city_talks/core/error/exceptions.dart';
import 'package:hive/hive.dart';

import '../../../data/model/chat_model.dart';
import '../../../domain/entities/chat_entity.dart';
import '../../../domain/repo/comunity_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../auth/domain/entites/auth_user_entites.dart';
import '../../../../../core/services/firebase_auth_service.dart';
import 'package:meta/meta.dart';

part 'chats_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final IChatRepository iChatRepository;
  final IMessageRepository iMessageRepository;
  final FirebaseAuthService firebaseAuthService;
  final ChatLocalDataSource chatLocalDataSource;
  late final String currentUserId;
  StreamSubscription? _usersStreamSubscription;
  List<AuthUserEntites> cachedChatUsers = [];
  bool _isClosed = false;

  ChatCubit(
    this.iMessageRepository, {
    required this.iChatRepository,
    required this.firebaseAuthService,
    required this.chatLocalDataSource,
  }) : super(ChatInitial()) {
    currentUserId = firebaseAuthService.getCurrentUser()!.uid;
  }

  void loadCachedChats() {
    final cachedChats = chatLocalDataSource.getAllChats();
    if (cachedChats.isNotEmpty) {
      emit(ChatUsersLoaded(
          cachedChats.map((model) => model.toEntity()).toList()));
    } else {
      emit(ChatUsersLoaded([]));
    }
  }

  Future<AuthUserEntites> loadUser(String userId) async {
    emit(UserLoading());
    try {
      final user = await iChatRepository.loadUser(uid: userId);
      return user.fold(
        (failure) {
          emit(Faliure(failure.message));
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

  // تحميل المحادثات
  Future<void> streamChatUsers() async {
    emit(LoadingChatUsers());
    try {
      // 1. جلب المحادثات المخزنة محليًا أولًا
      final localChats = chatLocalDataSource.getAllChats();
      if (localChats.isNotEmpty) {
        emit(ChatUsersLoaded(
            localChats.map((model) => model.toEntity()).toList()));
      }

      // 2. الاشتراك في تحديثات الخادم
      _usersStreamSubscription?.cancel();
      _usersStreamSubscription =
          iChatRepository.streamChatUsers(uid: currentUserId).listen(
        (event) {
          event.fold(
            (failure) => emit(Faliure(failure.message)),
            (remoteChats) async {
              // 3. حفظ المحادثات الجديدة/المحدثة محليًا
              for (final chatEntity in remoteChats) {
                final chatModel = ChatModel.fromEntity(chatEntity);
                await chatLocalDataSource.saveChat(chatModel);
              }

              // 4. تحميل بيانات المستخدمين المرتبطين
              final users = await Future.wait(
                remoteChats.map((chat) async {
                  final otherUserId = chat.participants.firstWhere(
                    (id) => id != currentUserId,
                    orElse: () => '',
                  );
                  return otherUserId.isNotEmpty
                      ? await loadUser(otherUserId)
                      : null;
                }),
              );

              // 5. إصدار البيانات المحدثة
              cachedChatUsers = users.whereType<AuthUserEntites>().toList();
              emit(ChatUsersLoaded(remoteChats));
            },
          );
        },
        onError: (e) {
          log('Error in stream: $e');
          emit(Faliure('Failed to load chats'));
        },
      );
    } catch (e) {
      emit(Faliure(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _isClosed = true;
    _usersStreamSubscription?.cancel();
    return super.close();
  }
}
