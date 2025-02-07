import 'dart:async';
import 'dart:developer';

import 'package:city_talks/View/coumminty/data/source/chat_local_data_source.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dartz/dartz.dart';

import '../../../../../core/error/failures.dart';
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
  final FirebaseAuthService firebaseAuthService;
  final ChatLocalDataSource chatLocalDataSource;
  final Connectivity _connectivity = Connectivity();

  late final String currentUserId;
  StreamSubscription? _usersStreamSubscription;
  StreamSubscription? _connectivitySubscription;
  List<AuthUserEntites> cachedChatUsers = [];
  bool _isClosed = false;

  bool _hasMore = true;

  ChatCubit({
    required this.iChatRepository,
    required this.firebaseAuthService,
    required this.chatLocalDataSource,
  }) : super(ChatInitial()) {
    currentUserId = firebaseAuthService.getCurrentUser()!.uid;
  }

  Future<void> loadCachedChats() async {
    try {
      final cachedChats = await chatLocalDataSource.getPaginatedChats().first;
      emit(ChatUsersLoaded(cachedChats.isNotEmpty
          ? cachedChats.map((model) => model.toEntity()).toList()
          : []));
    } catch (e) {
      log('Error loading cached chats: $e');
      emit(Faliure('Failed to load cached chats'));
    }
  }

  Future<void> streamChatUsers() async {
    if (_isClosed) return;

    try {
      // 1. جلب المحادثات المحلية أولًا
      final localChats = await _loadLocalChats();

      if (localChats.isNotEmpty) {
        // إذا كانت هناك بيانات محلية، قم بإصدار ChatUsersLoaded مباشرةً
        emit(ChatUsersLoaded(localChats));
      } else {
        // إذا لم تكن هناك بيانات محلية، قم بإصدار LoadingChatUsers
        emit(LoadingChatUsers());
      }

      // 2. الاشتراك في تحديثات الخادم
      await _setupServerStream();
    } catch (e) {
      log('Error in streamChatUsers: $e');
      emit(Faliure('Failed to setup chat stream'));
    }
  }

  Future<List<ChatEntity>> _loadLocalChats() async {
    try {
      final localChats = await chatLocalDataSource.getPaginatedChats().first;
      if (localChats.isEmpty) return [];

      final localChatEntities =
          localChats.map((chat) => chat.toEntity()).toList();
      await _loadUsersForChats(localChatEntities);

      return localChatEntities;
    } catch (e) {
      log('Error loading local chats: $e');
      return [];
    }
  }

  Future<void> _setupServerStream() async {
    _usersStreamSubscription?.cancel();
    _usersStreamSubscription =
        iChatRepository.streamChatUsers(uid: currentUserId).listen(
              _handleChatUpdates,
              onError: _handleStreamError,
            );
  }

  void _handleChatUpdates(Either<Failure, List<ChatEntity>> event) async {
    if (_isClosed) return;

    event.fold(
      (failure) => emit(Faliure(failure.message)),
      (remoteChats) async {
        if (remoteChats.isEmpty) {
          log('No new chats received from server.');
          return;
        }

        try {
          log('Merging local chats with remote chats...');
          final currentState = state;

          List<ChatEntity> updatedChats = [];
          if (currentState is ChatUsersLoaded) {
            updatedChats = _mergeChats(currentState.chat, remoteChats);
          } else {
            updatedChats = remoteChats;
          }

          log('Processing remote chats...');
          await _processRemoteChats(remoteChats);

          if (!_isClosed && updatedChats.isNotEmpty) {
            log('Emitting updated chats...');
            emit(ChatUsersLoaded(updatedChats));
          }
        } catch (e) {
          log('Error processing remote chats: $e');
        }
      },
    );
  }

  /// دمج المحادثات القديمة مع الجديدة بناءً على chatId
  List<ChatEntity> _mergeChats(
      List<ChatEntity> currentChats, List<ChatEntity> newChats) {
    final chatMap = Map<String, ChatEntity>.fromEntries(
      currentChats.map((chat) => MapEntry(chat.chatId, chat)),
    );

    for (final chat in newChats) {
      if (chatMap.containsKey(chat.chatId)) {
        // إذا كانت المحادثة موجودة، قم بتحديثها
        chatMap[chat.chatId] = chat;
      } else {
        // إذا كانت المحادثة جديدة، قم بإضافتها
        chatMap[chat.chatId] = chat;
      }
    }

    return chatMap.values.toList();
  }

  Future<void> _loadUsersForChats(List<ChatEntity> chats) async {
    final users = await Future.wait(
      chats.map((chat) async {
        final otherUserId = _getOtherUserId(chat.participants);
        return await loadUser(otherUserId);
      }),
    );
    cachedChatUsers = users.whereType<AuthUserEntites>().toList();
  }

  Future<void> _processRemoteChats(List<ChatEntity> remoteChats) async {
    try {
      // حفظ المحادثات الجديدة والمحدثة محليًا
      await Future.wait(remoteChats.map(
        (chatEntity) =>
            chatLocalDataSource.saveChat(ChatModel.fromEntity(chatEntity)),
      ));

      // تحميل المستخدمين الجدد
      final newChats = remoteChats
          .where((chat) => !cachedChatUsers
              .any((user) => user.uId == _getOtherUserId(chat.participants)))
          .toList();

      if (newChats.isNotEmpty) {
        await _loadUsersForChats(newChats);
      }
    } catch (e) {
      log('Error processing remote chats: $e');
    }
  }

  void _handleStreamError(dynamic error) {
    log('Stream error: $error');
    if (!_isClosed) {
      emit(Faliure('Failed to load chats'));
    }
  }

  String _getOtherUserId(List<String> participants) {
    return participants.firstWhere(
      (id) => id != currentUserId,
      orElse: () => '',
    );
  }

  Future<AuthUserEntites?> loadUser(String userId) async {
    try {
      final result = await iChatRepository.loadUser(uid: userId);
      return result.fold(
        (failure) => null,
        (user) => user,
      );
    } catch (e) {
      log('Error loading user: $e');
      return null;
    }
  }

  Future<void> loadMoreChats() async {
    if (!_hasMore || state is LoadingChatUsers) return;

    emit(LoadingChatUsers());

    try {
      final remoteStream =
          iChatRepository.streamChatUsers(uid: currentUserId).listen(
        (event) {
          event.fold(
            (failure) => emit(Faliure(failure.message)),
            (remoteChats) {
              if (remoteChats.isEmpty) {
                _hasMore = false;
              } else {
                emit(ChatUsersLoaded(
                    [...(state as ChatUsersLoaded).chat, ...remoteChats]));
              }
            },
          );
        },
        onError: (error) {
          emit(Faliure('Failed to load more chats'));
        },
      );

      await Future.delayed(const Duration(seconds: 1));
      remoteStream.cancel();
    } catch (e) {
      emit(Faliure('Failed to load more chats'));
    }
  }

  @override
  Future<void> close() {
    _isClosed = true;
    _usersStreamSubscription?.cancel();
    _connectivitySubscription?.cancel();
    return super.close();
  }
}
