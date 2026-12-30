import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../controllers/auth_controller.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import 'auth_error_banner.dart';
import 'auth_text_field.dart';

/// Login form widget (email-only, checks credentials against [AuthController]).
class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  AuthController get _auth => Get.find<AuthController>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    await _auth.login(
      identifier: _emailController.text,
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final obscure = _auth.obscurePassword.value;

      return Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Sign in to ${AppConstants.workspaceName}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Demo: testuser@gmail.com / 123456',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            AuthTextField(
              label: 'Email',
              hintText: 'testuser@gmail.com',
              controller: _emailController,
              prefixIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
            ),
            const SizedBox(height: 16),
            AuthTextField(
              label: 'Password',
              hintText: 'Enter password',
              controller: _passwordController,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: obscure,
              textInputAction: TextInputAction.done,
              validator: (value) =>
                  (value == null || value.isEmpty) ? 'Password is required' : null,
              onFieldSubmitted: (_) => _submit(),
              suffixIcon: IconButton(
                tooltip: obscure ? 'Show password' : 'Hide password',
                icon: Icon(
                  obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
                onPressed: _auth.togglePasswordVisibility,
              ),
            ),
            AuthErrorBanner(message: _auth.errorMessage.value),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: _submit,
              child: const Text('Sign In'),
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'New to Acme Workspace?',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                TextButton(
                  onPressed: _auth.toggleAuthMode,
                  child: const Text(
                    'Create account',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.activeChannel,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
