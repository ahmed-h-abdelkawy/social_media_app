part of 'current_user_cubit.dart';

sealed class CurrentUserState extends Equatable {
  const CurrentUserState();

  @override
  List<Object?> get props => [];
}

final class CurrentUserInitial extends CurrentUserState {
  const CurrentUserInitial();
}

final class CurrentUserLoaded extends CurrentUserState {
  final UserData user;

  const CurrentUserLoaded(this.user);

  @override
  List<Object?> get props => [user];
}

final class CurrentUserUnavailable extends CurrentUserState {
  const CurrentUserUnavailable();
}
