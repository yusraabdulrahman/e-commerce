import '../../core/constants/api_constants.dart';
import '../../core/utils/jwt_utils.dart';
import '../models/user_model.dart';
import '../services/api_client.dart';
import '../services/storage_service.dart';

class AuthRepository {
  final ApiClient _apiClient;
  final StorageService _storage;

  AuthRepository({ApiClient? apiClient, StorageService? storage})
      : _apiClient = apiClient ?? ApiClient(),
        _storage = storage ?? StorageService();

  /// Logs in via the Fake Store API and persists the session locally.
  /// Returns the auth token on success; throws [ApiException] otherwise.
  Future<String> login({required String username, required String password}) async {
    final response = await _apiClient.post(ApiConstants.login, {
      'username': username,
      'password': password,
    });

    final token = response is Map<String, dynamic> ? response['token'] as String? : null;
    if (token == null || token.isEmpty) {
      throw ApiException('Login failed. Please check your credentials.');
    }

    final userId = JwtUtils.extractUserId(token);
    await _storage.saveSession(token: token, username: username, userId: userId);
    return token;
  }

  Future<void> logout() => _storage.clearSession();

  Future<bool> hasActiveSession() async {
    final token = await _storage.getToken();
    return token != null && token.isNotEmpty;
  }

  Future<String?> getStoredUsername() => _storage.getUsername();

  /// Fetches the profile for the currently logged-in user. Falls back to
  /// matching by username against the full user list if the token didn't
  /// carry a decodable id (defensive — Fake Store API tokens are opaque
  /// mock tokens and their shape isn't formally guaranteed).
  Future<UserModel> fetchCurrentUserProfile() async {
    final userId = await _storage.getUserId();
    final username = await _storage.getUsername();

    if (userId != null) {
      final response = await _apiClient.get(ApiConstants.userById(userId));
      if (response is Map<String, dynamic>) {
        return UserModel.fromJson(response);
      }
    }

    if (username != null) {
      final response = await _apiClient.get(ApiConstants.users);
      if (response is List) {
        final match = response.cast<Map<String, dynamic>>().firstWhere(
              (u) => u['username'] == username,
              orElse: () => <String, dynamic>{},
            );
        if (match.isNotEmpty) return UserModel.fromJson(match);
      }
    }

    throw ApiException('Could not load your profile. Please try again.');
  }
}
