import 'package:flutter/material.dart';

import 'package:stalkwise/core/app_theme.dart';
import 'package:stalkwise/features/auth/auth_shared.dart';
import 'package:stalkwise/features/auth/auth_store.dart';
import 'package:stalkwise/features/auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;
  bool _isHandlingAction = false;

  static const _slides = [
    _OnboardingSlideData(
      title: 'Track every rupee with less friction',
      description:
          'See your spending, savings, and money habits in one calm place built for daily use.',
      icon: Icons.insights_rounded,
      accent: 'Smart insights',
    ),
    _OnboardingSlideData(
      title: 'Build better savings momentum',
      description:
          'Move from scattered transactions to clearer financial decisions with focused breakdowns and trends.',
      icon: Icons.savings_rounded,
      accent: 'Savings first',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handlePageChanged(int value) {
    if (!mounted) return;
    setState(() => _pageIndex = value);
  }

  int _activePage() {
    if (!_pageController.hasClients) {
      return _pageIndex;
    }

    final page = _pageController.page?.round() ?? _pageIndex;
    return (page.clamp(0, _slides.length - 1) as num).toInt();
  }

  Future<void> _handleGetStarted() async {
    if (_isHandlingAction) return;

    _isHandlingAction = true;
    final currentPage = _activePage();

    if (currentPage < _slides.length - 1) {
      await _pageController.animateToPage(
        currentPage + 1,
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      );
      if (mounted) {
        setState(() => _pageIndex = currentPage + 1);
      }
      _isHandlingAction = false;
      return;
    }

    await AuthStore.instance.markOnboardingSeen();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        buildAuthRoute(const LoginScreen()),
      );
    }
    _isHandlingAction = false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AuthBackdrop(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 12),
          const AuthLogo(size: 112),
          const SizedBox(height: 26),
          AuthGlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 360,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: _handlePageChanged,
                    itemBuilder: (context, index) {
                      final slide = _slides[index];
                      return _OnboardingSlide(slide: slide);
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _slides.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: index == _pageIndex ? 26 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: index == _pageIndex
                            ? AppTheme.primary
                            : Colors.white.withOpacity(0.18),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                AuthPrimaryButton(
                  label: 'Get Started',
                  onPressed: _handleGetStarted,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'A cleaner start to saving, spending, and understanding your money.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.slide,
  });

  final _OnboardingSlideData slide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _IllustrationPlaceholder(slide: slide),
          const SizedBox(height: 28),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            slide.description,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _IllustrationPlaceholder extends StatelessWidget {
  const _IllustrationPlaceholder({
    required this.slide,
  });

  final _OnboardingSlideData slide;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 168,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primary.withOpacity(0.16),
            const Color(0xFF13201B),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                slide.accent,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                  border: Border.all(color: Colors.white.withOpacity(0.10)),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.20),
                      blurRadius: 24,
                      spreadRadius: -10,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Icon(
                  slide.icon,
                  size: 38,
                  color: const Color(0xFF8EE9BC),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(
              4,
              (index) => Expanded(
                child: Container(
                  height: 8 + (index * 10),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: index.isEven
                        ? const Color(0xFF8EE9BC).withOpacity(0.86)
                        : AppTheme.primary.withOpacity(0.52),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String description;
  final IconData icon;
  final String accent;
}
