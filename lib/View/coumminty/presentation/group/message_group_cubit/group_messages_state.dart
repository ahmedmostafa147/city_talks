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
