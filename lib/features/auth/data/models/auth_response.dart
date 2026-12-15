class AuthResponse {
  const AuthResponse({
    required this.accessToken,
    required this.idToken,
    required this.tokenType,
    required this.expiresIn,
    required this.authenticated,
  });

  final String accessToken;
  final String idToken;
  final String tokenType;
  final int expiresIn;
  final bool authenticated;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access_token'] as String,
      idToken: json['id_token'] as String? ?? '',
      tokenType: json['token_type'] as String? ?? 'Bearer',
      expiresIn: json['expires_in'] as int? ?? 0,
      authenticated: json['authenticated'] as bool? ?? true,
    );
  }
}