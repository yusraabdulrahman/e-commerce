import 'dart:convert';

/// The Fake Store API returns a JWT on login but has no "current user"
/// endpoint. The token's payload embeds the user id, so we decode it
/// locally (no signature verification needed — we never trust this
/// value for anything security-sensitive, only to fetch the profile).
class JwtUtils {
  JwtUtils._();

  static Map<String, dynamic>? decodePayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      String normalized = base64Url.normalize(parts[1]);
      final payload = utf8.decode(base64Url.decode(normalized));
      final map = jsonDecode(payload);
      return map is Map<String, dynamic> ? map : null;
    } catch (_) {
      return null;
    }
  }

  /// Fake Store API tokens usually embed the user id under `user` or `sub`.
  static int? extractUserId(String token) {
    final payload = decodePayload(token);
    if (payload == null) return null;

    final dynamic raw = payload['user'] ?? payload['sub'] ?? payload['id'];
    if (raw is int) return raw;
    if (raw is String) return int.tryParse(raw);
    return null;
  }
}
