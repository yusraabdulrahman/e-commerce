import 'package:flutter/foundation.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.unknown;
  bool _isLoggingIn = false;
  String? _loginError;

  AuthStatus get status => _status;
  bool get isLoggingIn => _isLoggingIn;
  String? get loginError => _loginError;

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _isLoggingIn = true;
    _loginError = null;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    if (username == "demo" && password == "password") {
      _status = AuthStatus.authenticated;
      _isLoggingIn = false;
      notifyListeners();
      return true;
    } else {
      _loginError = "Invalid credentials";
      _isLoggingIn = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
