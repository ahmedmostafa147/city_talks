part of 'group_messages_cubit.dart';

abstract class GroupMessagesState extends Equatable {
  const GroupMessagesState();

  @override
  List<Object> get props => [];
}

class GroupMessagesInitial extends GroupMessagesState {}

class GroupMessagesLoading extends GroupMessagesState {}

class GroupMessagesLoaded extends GroupMessagesState {
  final List<GroupMessageEntity> groupMessages;
  const GroupMessagesLoaded(this.groupMessages);

  @override
  List<Object> get props => [groupMessages];
}

class GroupMessagesError extends GroupMessagesState {
  final String errorMessage;
  const GroupMessagesError(this.errorMessage);

  @override
  List<Object> get props => [errorMessage];
}

class GroupMessageStatusUpdated extends GroupMessagesState {
  final String messageId;
  final MessageGroupStatus status;
  const GroupMessageStatusUpdated(this.messageId, this.status);

  @override
  List<Object> get props => [messageId, status];
}

class MessageDelivered extends GroupMessagesState {
  final String messageId;
  const MessageDelivered(this.messageId);

  @override
  List<Object> get props => [messageId];
}

class MessageRead extends GroupMessagesState {
  final String messageId;
  const MessageRead(this.messageId);

  @override
  List<Object> get props => [messageId];
}

class GroupUnreadMessagesCountLoaded extends GroupMessagesState {
  final int count;
  const GroupUnreadMessagesCountLoaded(this.count);

  @override
  List<Object> get props => [count];
}

class GroupMessagesMarkedAsRead extends GroupMessagesState {}
