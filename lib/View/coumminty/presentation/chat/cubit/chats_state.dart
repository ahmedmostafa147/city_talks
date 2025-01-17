part of 'chats_cubit.dart';

@immutable
abstract class ChatState {}

class ChatInitial extends ChatState {}

class LoadingChatUsers extends ChatState {}

class ChatUsersLoaded extends ChatState {
  final List<ChatEntity> chat;
  ChatUsersLoaded(this.chat);
}

class ChatUsersError extends ChatState {
  final String errorMessage;
  ChatUsersError(this.errorMessage);
}

class UsersLoading extends ChatState {}

class UsersLoaded extends ChatState {
  final List<AuthUserEntites> users;
  UsersLoaded(this.users);
}

class UsersError extends ChatState {
  final String errorMessage;
  UsersError(this.errorMessage);
}

class UserLoading extends ChatState {}

class UserLoaded extends ChatState {
  final AuthUserEntites user;
  UserLoaded(this.user);
}

class UserError extends ChatState {
  final String errorMessage;
  UserError(this.errorMessage);
}