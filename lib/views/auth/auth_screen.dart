import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_theme.dart';
import '../../controllers/auth_controller.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import 'widgets/auth_text_field.dart';

/// Clean Login & Signup screen with validation, error banners, and local auth.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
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

  void _submit() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    FocusScope.of(context).unfocus();

    if (_auth.isLoginMode.value) {
      _auth.login(
        identifier: _emailController.text,
        password: _passwordController.text,
      );
    } else {
      _auth.signup(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
    }
  }

  void _fillDemoCredentials() {
    _auth.isLoginMode.value = true;
    _auth.errorMessage.value = '';
    _emailController.text = 'alex.rivera@acme.dev';
    _passwordController.text = 'password123';
    _formKey.currentState?.validate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceSubtle,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                elevation: 0,
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Obx(() {
                    final isLogin = _auth.isLoginMode.value;
                    final error = _auth.errorMessage.value;

                    return Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Brand mark
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.aubergine,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.tag_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                AppConstants.appName,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.aubergine,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            isLogin
                                ? 'Sign in to ${AppConstants.workspaceName}'
                                : 'Create your workspace account',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isLogin
                                ? 'Use any valid email/username & 6+ char password.'
                                : 'Stored in memory for simulated authentication.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 24),

                          if (!isLogin) ...[
                            AuthTextField(
                              label: 'Full name',
                              hintText: 'Alex Rivera',
                              controller: _nameController,
                              prefixIcon: Icons.person_outline_rounded,
                              validator: Validators.username,
                            ),
                            const SizedBox(height: 16),
                          ],

                          AuthTextField(
                            label: isLogin ? 'Email or username' : 'Work email',
                            hintText: isLogin
                                ? 'alex@acme.dev or alex'
                                : 'alex@acme.dev',
                            controller: _emailController,
                            prefixIcon: Icons.mail_outline_rounded,
                            keyboardType: TextInputType.emailAddress,
                            validator: isLogin
                                ? Validators.emailOrUsername
                                : Validators.email,
                          ),
                          const SizedBox(height: 16),

                          AuthTextField(
                            label: 'Password',
                            hintText: 'Minimum 6 characters',
                            controller: _passwordController,
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: _auth.obscurePassword.value,
                            textInputAction: TextInputAction.done,
                            validator: Validators.password,
                            onFieldSubmitted: (_) => _submit(),
                            suffixIcon: IconButton(
                              tooltip: _auth.obscurePassword.value
                                  ? 'Show password'
                                  : 'Hide password',
                              icon: Icon(
                                _auth.obscurePassword.value
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 20,
                              ),
                              onPressed: _auth.togglePasswordVisibility,
                            ),
                          ),

                          if (error.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.unreadBadge
                                    .withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.unreadBadge
                                      .withValues(alpha: 0.4),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: AppColors.unreadBadge,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      error,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.unreadBadge,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 22),
                          ElevatedButton(
                            onPressed: _submit,
                            child: Text(isLogin ? 'Sign In' : 'Create Account'),
                          ),
                          if (isLogin) ...[
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: _fillDemoCredentials,
                              icon: const Icon(Icons.flash_on_rounded, size: 18),
                              label: const Text('Fill Demo Credentials'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                isLogin
                                    ? 'New to Acme Workspace?'
                                    : 'Already have an account?',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  _auth.toggleAuthMode();
                                  _formKey.currentState?.reset();
                                },
                                child: Text(
                                  isLogin ? 'Create account' : 'Sign in',
                                  style: const TextStyle(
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
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
