import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/user_model.dart';
import '../data/seed/mock_data.dart';

/// Simple login/signup provider backed by an in-memory credentials list.
/// Only the currently logged-in user session is saved in SharedPreferences.
class AuthProvider extends ChangeNotifier {
  static const String loggedInUserKey = 'logged_in_user';

  final SharedPreferences _prefs;

  AuthProvider(this._prefs) {
    _restoreSession();
  }

  /// In-memory list of accounts, pre-filled from [MockData.users]
  /// (all built-in accounts use password `'123456'`).
  final List<({String email, String password, UserModel user})> _credentials =
      MockData.users
          .map(
            (user) => (
              email: user.email,
              password: MockData.demoPassword,
              user: user,
            ),
          )
          .toList();

  List<({String email, String password, UserModel user})> get credentials =>
      List.unmodifiable(_credentials);

  UserModel? currentUser;
  bool isLoginMode = true;
  bool obscurePassword = true;
  String errorMessage = '';

  bool get isAuthenticated => currentUser != null;

  static const List<int> _avatarPalette = [
    0xFF1164A3,
    0xFF007A5A,
    0xFF6B4FBB,
    0xFFD97706,
    0xFFE01E5A,
  ];

  void _restoreSession() {
    final raw = _prefs.getString(loggedInUserKey);
    if (raw == null || raw.isEmpty) return;
    currentUser = UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> _saveSession(UserModel user) async {
    await _prefs.setString(loggedInUserKey, jsonEncode(user.toJson()));
  }

  void toggleAuthMode() {
    isLoginMode = !isLoginMode;
    errorMessage = '';
    notifyListeners();
  }

  void togglePasswordVisibility() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  /// Signs in against the in-memory [_credentials] list.
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    errorMessage = '';
    final normalized = email.trim().toLowerCase();

    ({String email, String password, UserModel user})? match;
    for (final entry in _credentials) {
      if (entry.email.toLowerCase() == normalized) {
        match = entry;
        break;
      }
    }

    if (match == null || match.password != password) {
      errorMessage = 'Invalid email or password.';
      notifyListeners();
      return false;
    }

    currentUser = match.user;
    await _saveSession(match.user);
    notifyListeners();
    return true;
  }

  /// Adds a new account to [_credentials] (in memory only) and signs them in.
  Future<bool> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    errorMessage = '';
    final normalizedEmail = email.trim().toLowerCase();

    final exists = _credentials.any(
      (c) => c.email.toLowerCase() == normalizedEmail,
    );
    if (exists) {
      errorMessage =
          'An account with this email already exists. Please log in.';
      notifyListeners();
      return false;
    }

    final user = UserModel(
      id: 'u_local_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      title: 'Workspace Member',
      avatarColorValue: _avatarPalette[
          normalizedEmail.hashCode.abs() % _avatarPalette.length],
      status: UserStatus.online,
    );

    // Saved only in memory (not in local storage).
    _credentials.add((email: normalizedEmail, password: password, user: user));

    currentUser = user;
    await _saveSession(user);
    notifyListeners();
    return true;
  }

  /// Clears the saved session and returns to the auth screen.
  Future<void> logout() async {
    currentUser = null;
    errorMessage = '';
    await _prefs.remove(loggedInUserKey);
    notifyListeners();
  }
}
