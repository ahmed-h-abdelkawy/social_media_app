part of 'auth_cubit.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthSuccess extends AuthState {
  const AuthSuccess();
}

final class AuthPasswordResetEmailSent extends AuthState {
  const AuthPasswordResetEmailSent();
}

final class AuthFailure extends AuthState {
  final String error;

  const AuthFailure(this.error);

  @override
  List<Object?> get props => [error];
}

final class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

final class AuthEmailConfirmationRequired extends AuthState {
  const AuthEmailConfirmationRequired();
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

final class AuthAuthenticated extends AuthState {
  final UserData user;

  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}
