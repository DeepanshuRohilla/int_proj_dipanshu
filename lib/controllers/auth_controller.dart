import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/routes/app_routes.dart';
import '../data/models/user_model.dart';

/// Manages simulated authentication with in-memory credentials.
/// Only the currently logged-in user session is saved in SharedPreferences.
class AuthController extends GetxController {
  static const String loggedInUserKey = 'logged_in_user';

  final SharedPreferences _prefs;

  AuthController(this._prefs);

  // In-memory list of credentials, pre-seeded with one demo account.
  final List<({String email, String password, UserModel user})> _credentials = [
    (
      email: 'testuser@gmail.com',
      password: '123456',
      user: const UserModel(
        id: 'u_demo',
        name: 'Test User',
        email: 'testuser@gmail.com',
        title: 'Workspace Member',
        avatarColorValue: 0xFF1164A3,
        status: UserStatus.online,
      ),
    ),
  ];

  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final RxBool isLoginMode = true.obs;
  final RxBool obscurePassword = true.obs;
  final RxString errorMessage = ''.obs;

  static const List<int> _avatarPalette = [
    0xFF1164A3,
    0xFF007A5A,
    0xFF6B4FBB,
    0xFFD97706,
    0xFFE01E5A,
  ];

  bool get isAuthenticated => currentUser.value != null;

  @override
  void onInit() {
    super.onInit();
    _restoreSession();
  }

  void _restoreSession() {
    final raw = _prefs.getString(loggedInUserKey);
    if (raw == null || raw.isEmpty) return;
    currentUser.value =
        UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> _saveSession(UserModel user) async {
    await _prefs.setString(loggedInUserKey, jsonEncode(user.toJson()));
  }

  void toggleAuthMode() {
    isLoginMode.value = !isLoginMode.value;
    errorMessage.value = '';
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  /// Signs in against the in-memory [_credentials] list.
  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    errorMessage.value = '';
    final normalized = identifier.trim().toLowerCase();

    final match = _credentials.firstWhereOrNull(
      (c) =>
          c.email.toLowerCase() == normalized ||
          c.user.name.toLowerCase() == normalized,
    );

    if (match == null || match.password != password) {
      errorMessage.value = 'Invalid email/username or password.';
      return false;
    }

    currentUser.value = match.user;
    await _saveSession(match.user);
    Get.offAllNamed(AppRoutes.home);
    return true;
  }

  /// Adds a new user to the in-memory [_credentials] list and starts a session.
  Future<bool> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    errorMessage.value = '';
    final normalizedEmail = email.trim().toLowerCase();

    final exists = _credentials.any(
      (c) => c.email.toLowerCase() == normalizedEmail,
    );
    if (exists) {
      errorMessage.value =
          'An account with this email already exists. Please log in.';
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

    currentUser.value = user;
    await _saveSession(user);
    Get.offAllNamed(AppRoutes.home);
    return true;
  }

  /// Clears the saved session and returns to the login screen.
  Future<void> logout() async {
    currentUser.value = null;
    errorMessage.value = '';
    await _prefs.remove(loggedInUserKey);
    Get.offAllNamed(AppRoutes.auth);
  }
}
