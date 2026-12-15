import '../../../../core/storage/token_storage.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_response.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required TokenStorage tokenStorage,
  }) : _remoteDataSource = remoteDataSource,
       _tokenStorage = tokenStorage;

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  Future<void> signup({
    required String name,
    required String email,
    required String username,
    required String gender,
    required String password,
  }) {
    return _remoteDataSource.signup(
      name: name,
      email: email,
      gender: gender,
      username: username,
      password: password,
    );
  }

  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _remoteDataSource.login(
      email: email,
      password: password,
    );

    if (response.isAuthenticated) {
      await _tokenStorage.saveAccessToken(response.accessToken);
    }

    return response;
  }

  @override
  Future<void> verifyEmail({
    required String email,
    required String otpCode,
  }) {
    return _remoteDataSource.verifyEmail(
      email: email,
      otpCode: otpCode,
    );
  }

  @override
  Future<AuthResponse> refreshToken() async {
    final response = await _remoteDataSource.refreshToken();

    if (response.isAuthenticated) {
      await _tokenStorage.saveAccessToken(response.accessToken);
    }

    return response;
  }

  @override
  Future<void> logout() async {
    try {
      await _remoteDataSource.logout();
    } finally {
      await _tokenStorage.deleteAccessToken();
    }
  }
}
