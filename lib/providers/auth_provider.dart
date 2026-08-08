import 'package:flutter/foundation.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../data/services/api_client.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  AuthProvider({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  AuthStatus _status = AuthStatus.unknown;
  bool _isLoggingIn = false;
  String? _loginError;
  UserModel? _profile;
  bool _isLoadingProfile = false;
  String? _profileError;

  AuthStatus get status => _status;
  bool get isLoggingIn => _isLoggingIn;
  String? get loginError => _loginError;
  UserModel? get profile => _profile;
  bool get isLoadingProfile => _isLoadingProfile;
  String? get profileError => _profileError;

  /// Called once at startup to silently restore a saved session.
  Future<void> restoreSession() async {
    final active = await _repository.hasActiveSession();
    _status = active ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _isLoggingIn = true;
    _loginError = null;
    notifyListeners();

    try {
      await _repository.login(username: username, password: password);
      _status = AuthStatus.authenticated;
      _isLoggingIn = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _loginError = e.message;
      _isLoggingIn = false;
      notifyListeners();
      return false;
    } catch (_) {
      _loginError = 'An unexpected error occurred. Please try again.';
      _isLoggingIn = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    _status = AuthStatus.unauthenticated;
    _profile = null;
    notifyListeners();
  }

  Future<void> loadProfile({bool forceRefresh = false}) async {
    if (_profile != null && !forceRefresh) return;

    _isLoadingProfile = true;
    _profileError = null;
    notifyListeners();

    try {
      _profile = await _repository.fetchCurrentUserProfile();
    } on ApiException catch (e) {
      _profileError = e.message;
    } catch (_) {
      _profileError = 'Could not load your profile. Please try again.';
    } finally {
      _isLoadingProfile = false;
      notifyListeners();
    }
  }
}
