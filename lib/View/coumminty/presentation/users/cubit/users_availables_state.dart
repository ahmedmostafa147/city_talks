part of 'users_availables_cubit.dart';

sealed class UsersAvailablesState extends Equatable {
  const UsersAvailablesState();

  @override
  List<Object> get props => [];
}

final class UsersAvailablesInitial extends UsersAvailablesState {}

class UsersAvailablesLoading extends UsersAvailablesState {}

class UsersAvailablesLoaded extends UsersAvailablesState {
  final List<AuthUserEntites> users;
  const UsersAvailablesLoaded(this.users);
}

class UsersAvailablesError extends UsersAvailablesState {
  final String errorMessage;
  const UsersAvailablesError(this.errorMessage);
}
