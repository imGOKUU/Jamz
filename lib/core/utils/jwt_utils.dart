import 'dart:convert';

/// Reads claims from a JWT without verifying it (the server does that).
class JwtUtils {
  JwtUtils._();

  /// True when the token's `exp` is in the past (with [leeway]) or it can't
  /// be decoded. Tokens without `exp` are treated as not expired.
  static bool isExpired(
    String token, {
    Duration leeway = const Duration(seconds: 30),
  }) {
    try {
      final List<String> parts = token.split('.');
      if (parts.length != 3) return true;
      final Map<String, dynamic> payload = jsonDecode(
              utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))))
          as Map<String, dynamic>;
      final Object? exp = payload['exp'];
      if (exp is! num) return false;
      final DateTime expiresAt =
          DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000);
      return DateTime.now().add(leeway).isAfter(expiresAt);
    } catch (_) {
      return true;
    }
  }
}
