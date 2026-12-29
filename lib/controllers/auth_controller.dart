import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../data/models/user_model.dart';

/// Manages simulated authentication state in memory using GetX.
class AuthController extends GetxController {
  // Simple in-memory map storing signed-up accounts (email -> password & user).
  final Map<String, ({String password, UserModel user})> _registeredUsers = {};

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

  void toggleAuthMode() {
    isLoginMode.value = !isLoginMode.value;
    errorMessage.value = '';
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  /// Signs in using an in-memory registered account or creates a demo session.
  bool login({
    required String identifier,
    required String password,
  }) {
    errorMessage.value = '';
    final normalized = identifier.trim().toLowerCase();

    final existing = _registeredUsers[normalized];
    if (existing != null) {
      if (existing.password != password) {
        errorMessage.value = 'Incorrect password for this account.';
        return false;
      }
      currentUser.value = existing.user;
    } else {
      final email = normalized.contains('@')
          ? normalized
          : '$normalized@acme.dev';
      currentUser.value = UserModel(
        id: 'u_local_${normalized.hashCode.abs()}',
        name: _deriveDisplayName(identifier),
        email: email,
        title: 'Workspace Member',
        avatarColorValue: _avatarPalette[
            normalized.hashCode.abs() % _avatarPalette.length],
        status: UserStatus.online,
      );
    }

    Get.offAllNamed(AppRoutes.home);
    return true;
  }

  /// Registers a new user in memory and signs them in immediately.
  bool signup({
    required String name,
    required String email,
    required String password,
  }) {
    errorMessage.value = '';
    final normalizedEmail = email.trim().toLowerCase();

    if (_registeredUsers.containsKey(normalizedEmail)) {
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

    _registeredUsers[normalizedEmail] = (password: password, user: user);
    currentUser.value = user;
    Get.offAllNamed(AppRoutes.home);
    return true;
  }

  /// Clears the active user session and returns to the login screen.
  void logout() {
    currentUser.value = null;
    errorMessage.value = '';
    Get.offAllNamed(AppRoutes.auth);
  }

  String _deriveDisplayName(String identifier) {
    final base = identifier.trim().split('@').first;
    final parts = base.split(RegExp(r'[._\-\s]+'));
    final capitalized = parts
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1)}')
        .join(' ');
    return capitalized.isEmpty ? 'Demo User' : capitalized;
  }
}
