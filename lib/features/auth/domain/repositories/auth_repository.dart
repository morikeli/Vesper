import '../../data/models/auth_response.dart';

abstract class AuthRepository {
  Future<void> signup({
    required String name,
    required String email,
    required String username,
    required String gender,
    required String password,
  });

  Future<AuthResponse> login({
    required String email,
    required String password,
  });

  Future<void> verifyEmail({
    required String email,
    required String otpCode,
  });

  Future<AuthResponse> refreshToken();

  Future<void> logout();
}
