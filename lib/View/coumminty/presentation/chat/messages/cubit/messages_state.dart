part of 'messages_cubit.dart';

abstract class MessagesState {}

////////////////////////// حالات تحميل الرسائل////////////////////////
class MessagesInitial extends MessagesState {}

class MessagesLoading extends MessagesState {}

class MessagesLoadingMore extends MessagesState {}

class MessagesLoaded extends MessagesState {
  final List<MessageEntity> messages;
  MessagesLoaded(this.messages);
}

class MessagesError extends MessagesState {
  final String errorMessage;
  MessagesError(this.errorMessage);
}

////////////////////////// حالات ارسال الرسائل////////////////////////
class SendingMessage extends MessagesState {}

class MessageError extends MessagesState {
  final String errorMessage;
  MessageError(this.errorMessage);
}

class MessageStatusUpdated extends MessagesState {
  final String messageId;
  final MessageStatus status;
  MessageStatusUpdated(this.messageId, this.status);
}

class UnreadMessagesCountLoaded extends MessagesState {
  final int unreadCount;
  UnreadMessagesCountLoaded(this.unreadCount);

  List<Object> get props => [unreadCount];
}

class MessagesMarkedAsRead extends MessagesState {}
