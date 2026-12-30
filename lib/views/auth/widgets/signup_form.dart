import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../controllers/auth_controller.dart';
import '../../../core/utils/validators.dart';
import 'auth_error_banner.dart';
import 'auth_text_field.dart';

/// Sign-up form widget (creates a new account in [AuthController]'s memory list).
class SignupForm extends StatefulWidget {
  const SignupForm({super.key});

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  AuthController get _auth => Get.find<AuthController>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    await _auth.signup(
      name: _nameController.text,
      email: _emailController.text,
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
              'Create your workspace account',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'New accounts are kept in memory for this session.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            AuthTextField(
              label: 'Full name',
              hintText: 'Alex Rivera',
              controller: _nameController,
              prefixIcon: Icons.person_outline_rounded,
              validator: Validators.username,
            ),
            const SizedBox(height: 16),
            AuthTextField(
              label: 'Email',
              hintText: 'alex@acme.dev',
              controller: _emailController,
              prefixIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
            ),
            const SizedBox(height: 16),
            AuthTextField(
              label: 'Password',
              hintText: 'Minimum 6 characters',
              controller: _passwordController,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: obscure,
              textInputAction: TextInputAction.done,
              validator: Validators.password,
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
              child: const Text('Create Account'),
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Already have an account?',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                TextButton(
                  onPressed: _auth.toggleAuthMode,
                  child: const Text(
                    'Sign in',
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
