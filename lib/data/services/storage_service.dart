import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Wraps SharedPreferences so the rest of the app never touches raw
/// string keys. Handles both the auth session and the cart so a restart
/// restores exactly where the user left off.
class StorageService {
  static const String _keyToken = 'auth_token';
  static const String _keyUsername = 'auth_username';
  static const String _keyUserId = 'auth_user_id';
  static const String _keyCart = 'cart_items_v1';

  SharedPreferences? _prefsCache;

  Future<SharedPreferences> get _prefs async {
    return _prefsCache ??= await SharedPreferences.getInstance();
  }

  // ---------------- Auth session ----------------

  Future<void> saveSession({
    required String token,
    required String username,
    int? userId,
  }) async {
    final prefs = await _prefs;
    await prefs.setString(_keyToken, token);
    await prefs.setString(_keyUsername, username);
    if (userId != null) await prefs.setInt(_keyUserId, userId);
  }

  Future<String?> getToken() async => (await _prefs).getString(_keyToken);

  Future<String?> getUsername() async => (await _prefs).getString(_keyUsername);

  Future<int?> getUserId() async => (await _prefs).getInt(_keyUserId);

  Future<void> clearSession() async {
    final prefs = await _prefs;
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUsername);
    await prefs.remove(_keyUserId);
  }

  // ---------------- Cart ----------------

  /// Cart items are stored pre-serialized (as a JSON string list) so this
  /// service stays generic and doesn't need to import the CartItem model.
  Future<void> saveCartRaw(List<Map<String, dynamic>> items) async {
    final prefs = await _prefs;
    await prefs.setString(_keyCart, jsonEncode(items));
  }

  Future<List<Map<String, dynamic>>> loadCartRaw() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyCart);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<void> clearCart() async {
    final prefs = await _prefs;
    await prefs.remove(_keyCart);
  }
}
