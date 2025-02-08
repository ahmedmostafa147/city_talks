// chat_state.dart
import 'package:equatable/equatable.dart';
import '../../../data/model/chat_with_other_user.dart';

abstract class ChatState extends Equatable {
  const ChatState();
  @override
  List<Object> get props => [];
}

// الحالة الابتدائية
class ChatInitial extends ChatState {}

// حالة التحميل
class ChatLoading extends ChatState {}

// حالة البيانات الناجحة مع وجود قائمة دردشات
class ChatLoaded extends ChatState {
  final List<ChatWithOtherUser> chats;

  const ChatLoaded(this.chats);

  @override
  List<Object> get props => [chats];
}

// حالة الخطأ
class ChatError extends ChatState {
  final String error;

  const ChatError(this.error);

  @override
  List<Object> get props => [error];
}
