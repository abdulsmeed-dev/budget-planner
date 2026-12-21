import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Manages login state for the whole app using Provider.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = true;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  /// Checks if a user session was saved previously.
  Future<void> loadSession() async {
    _isLoading = true;
    notifyListeners();

    _currentUser = await _authService.getCurrentUser();
    _isLoading = false;
    notifyListeners();
  }

  /// Registers a new account. Returns error message if something fails.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final error = await _authService.register(
      name: name,
      email: email,
      password: password,
    );
    if (error == null) {
      _currentUser = await _authService.getCurrentUser();
      notifyListeners();
    }
    return error;
  }

  /// Logs in an existing user. Returns error message if something fails.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      _currentUser = await _authService.login(
        email: email,
        password: password,
      );
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  /// Logs out the current user and clears the saved session.
  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    notifyListeners();
  }
}

