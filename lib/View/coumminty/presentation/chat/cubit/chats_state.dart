part of 'chats_cubit.dart';

@immutable
abstract class ChatState {}

class ChatInitial extends ChatState {}

class LoadingChatUsers extends ChatState {}

class ChatUsersLoaded extends ChatState {
  final List<ChatEntity> chat;
  ChatUsersLoaded(this.chat);
}

class UserLoading extends ChatState {}

class UserLoaded extends ChatState {
  final AuthUserEntites user;
  UserLoaded(this.user);
}

class Faliure extends ChatState {
  final String errorMessage;
  Faliure(this.errorMessage);
}
class ChatErrorState extends ChatState {
  final String message;
   ChatErrorState({required this.message});

  List<Object?> get props => [message];
}