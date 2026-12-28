import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

final class LoginRequested extends AuthEvent {
  const LoginRequested({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

final class SignupRequested extends AuthEvent {
  const SignupRequested({
    required this.name,
    required this.email,
    required this.username,
    required this.gender,
    required this.password,
  });

  final String name;
  final String email;
  final String username;
  final String gender;
  final String password;

  @override
  List<Object?> get props => [name, email, username, gender, password];
}

final class VerifyEmailRequested extends AuthEvent {
  const VerifyEmailRequested({required this.email, required this.otpCode});

  final String email;
  final String otpCode;

  @override
  List<Object?> get props => [email, otpCode];
}

final class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}

final class RefreshTokenRequested extends AuthEvent {
  const RefreshTokenRequested();
}

final class SessionRestoreRequested extends AuthEvent {
  const SessionRestoreRequested();
}