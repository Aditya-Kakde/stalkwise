import 'package:flutter/material.dart';

import 'package:stalkwise/core/app_theme.dart';
import 'package:stalkwise/features/auth/auth_shared.dart';
import 'package:stalkwise/features/auth/auth_store.dart';
import 'package:stalkwise/features/auth/login_screen.dart';
import 'package:stalkwise/features/navigation/app_shell_screen.dart';
import 'package:stalkwise/services/biometric_service.dart';

class BiometricLockScreen extends StatefulWidget {
  const BiometricLockScreen({super.key});

  @override
  State<BiometricLockScreen> createState() => _BiometricLockScreenState();
}

class _BiometricLockScreenState extends State<BiometricLockScreen> {
  final BiometricService _biometricService = BiometricService();
  bool _authenticating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _unlock();
    });
  }

  Future<void> _unlock() async {
    if (_authenticating) {
      return;
    }

    setState(() {
      _authenticating = true;
      _errorMessage = null;
    });

    final unlocked = await _biometricService.authenticate();
    if (!mounted) {
      return;
    }

    if (unlocked) {
      Navigator.of(context).pushReplacement(
        buildAuthRoute(const AppShellScreen()),
      );
      return;
    }

    setState(() {
      _authenticating = false;
      _errorMessage = 'Authentication was cancelled or failed.';
    });
  }

  Future<void> _logout() async {
    await AuthStore.instance.logout();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      buildAuthRoute(const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AuthBackdrop(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: AuthGlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primary.withOpacity(0.14),
                    border: Border.all(
                      color: AppTheme.primary.withOpacity(0.20),
                    ),
                  ),
                  child: Icon(
                    Icons.fingerprint_rounded,
                    color: AppTheme.primaryBright,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Unlock Stalkwise',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage ??
                      'Use your saved biometric to access your financial data.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _authenticating ? null : _unlock,
                    child: _authenticating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Unlock with biometrics'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _authenticating ? null : _logout,
                    child: const Text('Logout'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
