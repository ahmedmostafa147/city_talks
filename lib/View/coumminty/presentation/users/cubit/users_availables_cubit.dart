import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../auth/domain/entites/auth_user_entites.dart';
import '../../../domain/repo/comunity_repo.dart';

part 'users_availables_state.dart';

class UsersAvailablesCubit extends Cubit<UsersAvailablesState> {
  final IChatRepository iChatRepository;
  final FirebaseAuthService firebaseAuthService;
  late final String currentUserId;
  StreamSubscription? _usersStreamSubscription;
  List<AuthUserEntites> cachedChatUsers = [];
  bool _isClosed = false;

  UsersAvailablesCubit({
    required this.iChatRepository,
    required this.firebaseAuthService,
  }) : super(UsersAvailablesInitial()) {
    currentUserId = firebaseAuthService.getCurrentUser()!.uid;
    usersAvailables();
  }

  @override
  Future<void> close() {
    _isClosed = true;
    _usersStreamSubscription?.cancel();
    return super.close();
  }

  Future<void> usersAvailables() async {
    if (_isClosed) return;
    emit(UsersAvailablesLoading());
    _usersStreamSubscription?.cancel();
    try {
      final users = await iChatRepository.loadUsersWithoutChat(
        currentUserId: currentUserId,
      );

      users.fold(
        (failure) {
          log("Failure in Cubit: ${failure.message}");
          emit(UsersAvailablesError(failure.message));
        },
        (users) {
          if (state != UsersAvailablesLoaded(users)) {
            emit(UsersAvailablesLoaded(users));
          }
        },
      );
      log("Users in Cubit: $users");
    } catch (e) {
      emit(UsersAvailablesError(e.toString()));
      log(e.toString());
    }
  }
}
