import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/routes/app_routes.dart';
import '../data/models/user_model.dart';
import '../data/seed/mock_data.dart';
import 'chat_controller.dart';

/// Simple login/signup controller backed by an in-memory credentials list.
/// Only the currently logged-in user session is persisted in SharedPreferences.
class AuthController extends GetxController {
  static const String loggedInUserKey = 'logged_in_user';

  final SharedPreferences _prefs;

  AuthController(this._prefs);

  /// In-memory list of accounts. Pre-filled with all users from [MockData.users]
  /// (every built-in user uses password `'123456'`).
  final RxList<({String email, String password, UserModel user})> credentials =
      MockData.users
          .map(
            (user) => (
              email: user.email,
              password: MockData.demoPassword,
              user: user,
            ),
          )
          .toList()
          .obs;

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

  /// Signs in against the in-memory [credentials] list.
  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    errorMessage.value = '';
    final normalized = identifier.trim().toLowerCase();

    final match = credentials.firstWhereOrNull(
      (c) => c.email.toLowerCase() == normalized,
    );

    if (match == null || match.password != password) {
      errorMessage.value = 'Invalid email or password.';
      return false;
    }

    currentUser.value = match.user;
    await _saveSession(match.user);
    _resetChatSelection();
    Get.offAllNamed(AppRoutes.home);
    return true;
  }

  /// Adds a new user to [credentials] (in memory only) and signs them in.
  Future<bool> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    errorMessage.value = '';
    final normalizedEmail = email.trim().toLowerCase();

    final exists = credentials.any(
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
    credentials.add((email: normalizedEmail, password: password, user: user));

    currentUser.value = user;
    await _saveSession(user);
    _resetChatSelection();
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

  void _resetChatSelection() {
    if (Get.isRegistered<ChatController>()) {
      Get.find<ChatController>().selectDefaultChannel();
    }
  }
}
