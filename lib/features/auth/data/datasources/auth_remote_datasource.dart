import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../models/auth_response.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(ApiClient apiClient) : _dio = apiClient.dio;

  final Dio _dio;

  Future<void> signup({
    required String name,
    required String email,
    required String username,
    required String gender,
    required String password,
  }) async {
    await _dio.post(
      '/auth/signup',
      data: {
        'name': name,
        'email': email,
        'username': username,
        'gender': gender,
        'password': password,
      },
    );
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'password': password},
    );

    return AuthResponse.fromJson(response.data!);
  }

  Future<void> verifyEmail({
    required String email,
    required String otpCode,
  }) async {
    await _dio.post(
      '/auth/verification',
      data: {'email': email, 'otp': otpCode},
    );
  }

  Future<AuthResponse> refreshToken() async {
    final response = await _dio.post<Map<String, dynamic>>('/auth/refresh-token');

    return AuthResponse.fromJson(response.data!);
  }

  Future<void> logout() async {
    await _dio.post('/auth/logout');
  }
}
