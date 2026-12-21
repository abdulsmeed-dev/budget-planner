import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Manages login state and auth screen UI state using Provider (no setState).
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _hideLoginPassword = true;
  bool _hideSignupPassword = true;
  bool _hideConfirmPassword = true;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  bool get isSubmitting => _isSubmitting;
  bool get hideLoginPassword => _hideLoginPassword;
  bool get hideSignupPassword => _hideSignupPassword;
  bool get hideConfirmPassword => _hideConfirmPassword;

  void toggleLoginPassword() {
    _hideLoginPassword = !_hideLoginPassword;
    notifyListeners();
  }

  void toggleSignupPassword() {
    _hideSignupPassword = !_hideSignupPassword;
    notifyListeners();
  }

  void toggleConfirmPassword() {
    _hideConfirmPassword = !_hideConfirmPassword;
    notifyListeners();
  }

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
    _isSubmitting = true;
    notifyListeners();

    final error = await _authService.register(
      name: name,
      email: email,
      password: password,
    );
    if (error == null) {
      _currentUser = await _authService.getCurrentUser();
    }
    _isSubmitting = false;
    notifyListeners();
    return error;
  }

  /// Logs in an existing user. Returns error message if something fails.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      _currentUser = await _authService.login(
        email: email,
        password: password,
      );
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Logs out the current user and clears the saved session.
  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    notifyListeners();
  }
}
