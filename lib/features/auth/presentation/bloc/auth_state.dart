import 'package:equatable/equatable.dart';

import '../../data/models/auth_response.dart';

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

final class AuthSignupSuccess extends AuthState {
  const AuthSignupSuccess({required this.username});

  final String username;

  @override
  List<Object?> get props => [username];
}

final class AuthEmailVerified extends AuthState {
  const AuthEmailVerified();
}

final class IsAuthenticated extends AuthState {
  const IsAuthenticated({required this.response});

  final AuthResponse response;

  @override
  List<Object?> get props => [response];
}

final class AuthLoggedOut extends AuthState {
  const AuthLoggedOut();
}

final class LoginFailure extends AuthState {
  const LoginFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class SignupFailure extends AuthState {
  const SignupFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class VerifyEmailFailure extends AuthState {
  const VerifyEmailFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class RefreshAccessTokenFailure extends AuthState {
  const RefreshAccessTokenFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class LogoutFailure extends AuthState {
  const LogoutFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class SessionRestoring extends AuthState {
  const SessionRestoring();
}