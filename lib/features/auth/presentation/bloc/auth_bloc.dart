import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<SignupRequested>(_onSignupRequested);
    on<VerifyEmailRequested>(_onVerifyEmailRequested);
    on<RefreshTokenRequested>(_onRefreshTokenRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }

  final AuthRepository _authRepository;

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      final response = await _authRepository.login(
        email: event.email,
        password: event.password,
      );

      if (!response.authenticated) {
        emit(const LoginFailure('Authentication was not completed!'));
        return;
      }

      emit(AuthAuthenticated(response: response));
    } catch (error) {
      emit(LoginFailure(_errorMessage(error)));
    }
  }

  Future<void> _onSignupRequested(
    SignupRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      await _authRepository.signup(
        name: event.name,
        email: event.email,
        username: event.username,
        gender: event.gender,
        password: event.password,
      );

      emit(AuthSignupSuccess(username: event.username));
    } catch (error) {
      emit(SignupFailure(_errorMessage(error)));
    }
  }

  Future<void> _onVerifyEmailRequested(
    VerifyEmailRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      await _authRepository.verifyEmail(
        email: event.email,
        otpCode: event.otpCode,
      );

      emit(const AuthEmailVerified());
    } catch (error) {
      emit(VerifyEmailFailure(_errorMessage(error)));
    }
  }

  Future<void> _onRefreshTokenRequested(
    RefreshTokenRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      final response = await _authRepository.refreshToken();

      if (!response.authenticated) {
        emit(
          const RefreshAccessTokenFailure(
            'Your session could not be refreshed! Please login again.',
          ),
        );
        return;
      }

      emit(AuthAuthenticated(response: response));
    } catch (error) {
      emit(RefreshAccessTokenFailure(_errorMessage(error)));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      await _authRepository.logout();
      emit(const AuthInitial());
    } catch (error) {
      emit(LogoutFailure(_errorMessage(error)));
    }
  }

  String _errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;

      if (data is Map<String, dynamic>) {
        final detail = data["detail"];

        if (detail is String) {
          return detail;
        }

        if (detail is List && detail.isNotEmpty) {
          return detail
              .map((item) => item is Map ? item['msg'] : item.toString())
              .join('\n');
        }

        final message = data["detail"];
        if (message is String) {
          return message;
        }
      }

      return error.message ?? 'A network error occurred!';
    }

    return 'Something went wrong! Please try again.';
  }
}
