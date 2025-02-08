// chat_cubit.dart
import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../domain/repo/comunity_repo.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final IChatRepository chatRepository;

  ChatCubit(this.chatRepository) : super(ChatInitial());

  final currentUserId = FirebaseAuth.instance.currentUser!.uid;
  Future<void> loadChats() async {
    try {
      emit(ChatLoading());
      final result =
          await chatRepository.getChatsWithOtherUsers(uid: currentUserId);
      result.fold((failure) => emit(ChatError(failure.message)),
          (chats) => emit(ChatLoaded(chats)));
    } catch (e) {
      emit(ChatError("حدث خطأ غير متوقع: $e"));
    }
  }
}
