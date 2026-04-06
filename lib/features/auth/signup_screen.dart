import 'package:flutter/material.dart';

import 'package:stalkwise/core/app_theme.dart';
import 'package:stalkwise/features/auth/auth_shared.dart';
import 'package:stalkwise/features/auth/auth_store.dart';
import 'package:stalkwise/features/auth/login_screen.dart';
import 'package:stalkwise/features/navigation/app_shell_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    FocusScope.of(context).unfocus();
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (name.isEmpty) {
      setState(() => _errorText = 'Please enter your name');
      return;
    }

    if (!isValidEmail(email)) {
      setState(() => _errorText = 'Please enter a valid email');
      return;
    }

    if (password.length < 6) {
      setState(() => _errorText = 'Password must be at least 6 characters');
      return;
    }

    await AuthStore.instance.register(
      name: name,
      email: email,
      password: password,
    );
    if (!mounted) {
      return;
    }
    setState(() => _errorText = null);
    Navigator.of(context).pushReplacement(
      buildAuthRoute(const AppShellScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthBackdrop(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              const AuthHeader(
                title: 'Create your account',
                subtitle:
                    'Set up your profile and get a cleaner start to tracking money.',
                compact: true,
              ),
              const SizedBox(height: 24),
              AuthGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthTextField(
                      label: 'Name',
                      hintText: 'Your full name',
                      controller: _nameController,
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      label: 'Email',
                      hintText: 'you@example.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      label: 'Password',
                      hintText: 'Create a password',
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    if (_errorText != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.expense.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppTheme.expense.withOpacity(0.22),
                          ),
                        ),
                        child: Text(
                          _errorText!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: const Color(0xFFFFB8B8),
                              ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    AuthPrimaryButton(
                      label: 'Create Account',
                      onPressed: _createAccount,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account?',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              buildAuthRoute(const LoginScreen()),
                            );
                          },
                          child: const Text('Log in'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
