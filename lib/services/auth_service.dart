import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import 'database_helper.dart';

/// Handles local Sign Up, Login, Logout, and session persistence.
class AuthService {
  static const String _sessionKey = 'logged_in_user_id';
  final DatabaseHelper _db = DatabaseHelper.instance;

  /// Hashes the password with the user's email as salt using SHA-256
  /// so plain-text passwords are never stored in SQLite.
  String hashPassword(String email, String password) {
    final salted = '${email.toLowerCase().trim()}:$password';
    final bytes = utf8.encode(salted);
    return sha256.convert(bytes).toString();
  }

  /// Registers a new user and saves their session.
  /// Returns an error message on failure, or `null` on success.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.toLowerCase().trim();
    final existing = await _db.getUserByEmail(cleanEmail);
    if (existing != null) {
      return 'An account with this email already exists.';
    }

    final user = UserModel(
      name: name.trim(),
      email: cleanEmail,
      passwordHash: hashPassword(cleanEmail, password),
    );
    final userId = await _db.insertUser(user);
    await _saveSession(userId);
    return null;
  }

  /// Verifies email/password and saves the active session.
  /// Returns the logged-in [UserModel], or throws a simple message on error.
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.toLowerCase().trim();
    final user = await _db.getUserByEmail(cleanEmail);
    if (user == null) {
      throw Exception('No account found with this email.');
    }

    final expectedHash = hashPassword(cleanEmail, password);
    if (user.passwordHash != expectedHash) {
      throw Exception('Incorrect password. Please try again.');
    }

    await _saveSession(user.id!);
    return user;
  }

  /// Loads the currently logged-in user from saved session, if any.
  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(_sessionKey);
    if (userId == null) return null;
    return _db.getUserById(userId);
  }

  /// Clears the saved user session.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  Future<void> _saveSession(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_sessionKey, userId);
  }
}

