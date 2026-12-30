import 'dart:convert';

class JwtUtils {
  const JwtUtils._();

  static String? getSubject(String token) {
    try {
      final parts = token.split('.');

      if (parts.length != 3) {
        return null;
      }

      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );

      final claims = jsonDecode(payload) as Map<String, dynamic>;

      final sub = claims['sub'];

      if (sub is! String || sub.isEmpty) {
        return null;
      }

      return sub;
    } catch (_) {
      return null;
    }
  }
}
