import '../../../../core/utils/jwt_utils.dart';

class AuthResponse {
  const AuthResponse({
    required this.accessToken,
    required this.idToken,
    required this.tokenType,
    required this.expiresIn,
    required this.isAuthenticated,
    required this.message,
    required this.isVerified,
  });

  final String message;
  final String accessToken;
  final String idToken;
  final String tokenType;
  final int expiresIn;
  final bool isAuthenticated;
  final bool isVerified;

  String? get userId => JwtUtils.getSubject(accessToken);

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access_token'] as String? ?? '',
      idToken: json['id_token'] as String? ?? '',
      tokenType: json['token_type'] as String? ?? 'Bearer',
      expiresIn: json['expires_in'] as int? ?? 0,
      isAuthenticated: json['is_authenticated'] as bool? ?? false,
      message: json['message'] as String,
      isVerified: json['is_verified'] as bool? ?? false,
    );
  }
}
