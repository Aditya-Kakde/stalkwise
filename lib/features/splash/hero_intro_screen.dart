import 'package:flutter/material.dart';

import 'package:stalkwise/core/app_theme.dart';
import 'package:stalkwise/features/auth/auth_shared.dart';
import 'package:stalkwise/features/auth/biometric_lock_screen.dart';
import 'package:stalkwise/features/auth/onboarding_screen.dart';
import 'package:stalkwise/features/auth/auth_store.dart';
import 'package:stalkwise/features/auth/login_screen.dart';
import 'package:stalkwise/features/navigation/app_shell_screen.dart';
import 'package:stalkwise/providers/app_settings_provider.dart';

class HeroIntroScreen extends StatefulWidget {
  const HeroIntroScreen({super.key});

  @override
  State<HeroIntroScreen> createState() => _HeroIntroScreenState();
}

class _HeroIntroScreenState extends State<HeroIntroScreen>
    with TickerProviderStateMixin {
  static const _navDelay = Duration(milliseconds: 2400);

  late final AnimationController _intro;
  late final AnimationController _glow;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _nameOpacity;
  late final Animation<double> _taglineOpacity;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..forward();

    _glow = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    _logoFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.0, 0.40, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.0, 0.46, curve: Curves.easeOutCubic),
      ),
    );
    _nameOpacity = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.24, 0.58, curve: Curves.easeOut),
    );
    _taglineOpacity = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.48, 0.86, curve: Curves.easeOut),
    );

    Future<void>.delayed(_navDelay, () {
      if (!mounted) return;
      final authStore = AuthStore.instance;
      final settings = AppSettingsProvider.instance;
      Navigator.of(context).pushReplacement(
        buildAuthRoute(
          authStore.isAuthenticated
              ? settings.biometricLockEnabled
                  ? const BiometricLockScreen()
                  : const AppShellScreen()
              : authStore.hasSeenOnboarding
                  ? const LoginScreen()
                  : const OnboardingScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF050907),
              Color(0xFF0B0F0E),
              Color(0xFF102019),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: -80,
                left: -36,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.accentGlow.withOpacity(0.54),
                          blurRadius: 150,
                          spreadRadius: 36,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: AuthGlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 34,
                    ),
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_intro, _glow]),
                      builder: (context, child) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FadeTransition(
                              opacity: _logoFade,
                              child: ScaleTransition(
                                scale: _logoScale,
                                child: Transform.scale(
                                  scale: 1 + (_glow.value * 0.02),
                                  child: const AuthLogo(size: 150),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            FadeTransition(
                              opacity: _nameOpacity,
                              child: Text(
                                'Stalkwise',
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: AppTheme.textPrimary,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.8,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            FadeTransition(
                              opacity: _taglineOpacity,
                              child: Text(
                                'India\'s first one stop savings platform',
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(height: 1.5),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
