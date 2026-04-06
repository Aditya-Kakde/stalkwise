import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:stalkwise/core/app_theme.dart';
import 'package:stalkwise/features/auth/auth_shared.dart';
import 'package:stalkwise/features/auth/auth_store.dart';
import 'package:stalkwise/features/auth/login_screen.dart';
import 'package:stalkwise/features/insights/insights_engine.dart';
import 'package:stalkwise/features/profile/export_data_screen.dart';
import 'package:stalkwise/features/profile/help_screen.dart';
import 'package:stalkwise/features/profile/security_screen.dart';
import 'package:stalkwise/features/profile/settings_screen.dart';
import 'package:stalkwise/features/savings/savings_store.dart';
import 'package:stalkwise/features/shared/retention_widgets.dart';
import 'package:stalkwise/features/transactions/transaction_data.dart';
import 'package:stalkwise/providers/app_settings_provider.dart';
import 'package:stalkwise/services/biometric_service.dart';
import 'package:stalkwise/theme/theme_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = context.watch<ThemeProvider>();
    final settingsProvider = context.watch<AppSettingsProvider>();
    final biometricService = BiometricService();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: AuthStore.instance,
          builder: (context, child) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Profile',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 20),
                _ProfileHeaderCard(user: AuthStore.instance.registeredUser),
                const SizedBox(height: 18),
                ...[
                  _ProfileOption(
                    icon: Icons.palette_outlined,
                    title: 'Appearance',
                    subtitle: themeProvider.isDarkMode
                        ? 'Dark mode'
                        : 'Light mode',
                    trailing: Switch.adaptive(
                      value: themeProvider.isDarkMode,
                      onChanged: (value) {
                        themeProvider.setTheme(value);
                      },
                    ),
                    showChevron: false,
                  ),
                  _ProfileOption(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SettingsScreen(),
                        ),
                      );
                    },
                  ),
                  _ProfileOption(
                    icon: Icons.fingerprint_rounded,
                    title: 'Biometric Lock',
                    subtitle: settingsProvider.biometricLockEnabled
                        ? 'Enabled on launch'
                        : 'Disabled',
                    trailing: Switch.adaptive(
                      value: settingsProvider.biometricLockEnabled,
                      onChanged: (value) async {
                        if (!value) {
                          await settingsProvider.setBiometricLockEnabled(false);
                          return;
                        }

                        final supported = await biometricService.isSupported();
                        if (!context.mounted) {
                          return;
                        }
                        if (!supported) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Biometric authentication is not available on this device.',
                              ),
                            ),
                          );
                          return;
                        }

                        final authenticated =
                            await biometricService.authenticate();
                        if (!context.mounted) {
                          return;
                        }
                        if (!authenticated) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Biometric verification failed. Lock was not enabled.',
                              ),
                            ),
                          );
                          return;
                        }

                        await settingsProvider.setBiometricLockEnabled(true);
                      },
                    ),
                    showChevron: false,
                  ),
                  _ProfileOption(
                    icon: Icons.currency_exchange_rounded,
                    title: 'Currency',
                    subtitle: settingsProvider.currency.code,
                    trailing: DropdownButtonHideUnderline(
                      child: DropdownButton<AppCurrency>(
                        value: settingsProvider.currency,
                        dropdownColor: AppTheme.cardElevated,
                        borderRadius: BorderRadius.circular(16),
                        icon: Icon(
                          Icons.expand_more_rounded,
                          color: AppTheme.textSecondary,
                        ),
                        items: AppCurrency.values.map((currency) {
                          return DropdownMenuItem<AppCurrency>(
                            value: currency,
                            child: Text('${currency.symbol} ${currency.code}'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value == null) {
                            return;
                          }
                          settingsProvider.setCurrency(value);
                        },
                      ),
                    ),
                    showChevron: false,
                  ),
                  _ProfileOption(
                    icon: Icons.lock_outline_rounded,
                    title: 'Security',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SecurityScreen(),
                        ),
                      );
                    },
                  ),
                  _ProfileOption(
                    icon: Icons.help_outline_rounded,
                    title: 'Help Center',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const HelpScreen(),
                        ),
                      );
                    },
                  ),
                  _ProfileOption(
                    icon: Icons.file_download_outlined,
                    title: 'Export Data',
                    subtitle: 'Download or share your transactions',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ExportDataScreen(),
                        ),
                      );
                    },
                  ),
                  _ProfileOption(
                    icon: Icons.logout_rounded,
                    title: 'Logout',
                    onTap: () async {
                      await AuthStore.instance.logout();
                      if (!context.mounted) {
                        return;
                      }
                      Navigator.of(context).pushAndRemoveUntil(
                        buildAuthRoute(const LoginScreen()),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({
    required this.user,
  });

  final AuthUser? user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: SavingsStore.instance,
      builder: (context, child) {
        final store = SavingsStore.instance;
        final totalSaved = store.totalSavedAcrossGoals();
        final featuredGoal = store.featuredGoal;
        final streak = featuredGoal == null ? 0 : store.currentStreak(featuredGoal);
        final activeGoals = store.goals.length;
        final totalXp = InsightsEngine.profileXp(
          totalSaved: totalSaved,
          streak: streak,
          activeGoals: activeGoals,
        );
        final levelProgress = InsightsEngine.resolveLevelProgress(totalXp);
        final achievements = InsightsEngine.achievementBadges(
          streak: streak,
          level: levelProgress.currentLevel,
          activeGoals: activeGoals,
        );

        return Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: AppTheme.surfaceGradient(highlighted: true),
            border: Border.all(color: AppTheme.border),
            boxShadow: AppTheme.depthShadow(highlighted: true),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _ProfileAvatar(name: user?.name),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Stalkwise User',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? 'user@stalkwise.app',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _LevelBadge(
                          label: 'Level ${levelProgress.currentLevel} Saver',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                '${levelProgress.currentXp} XP of ${levelProgress.xpThreshold} XP',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              LevelProgressBar(progress: levelProgress.progress),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _ProfileStatChip(
                    icon: Icons.local_fire_department_rounded,
                    iconColor: const Color(0xFFFF925C),
                    label: '$streak day streak',
                  ),
                  _ProfileStatChip(
                    icon: Icons.savings_rounded,
                    iconColor: const Color(0xFF7FE8B3),
                    label: formatCurrency(totalSaved),
                  ),
                  _ProfileStatChip(
                    icon: Icons.flag_rounded,
                    iconColor: const Color(0xFFA7F3CB),
                    label: '$activeGoals active goals',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: achievements
                    .map((item) => _LevelBadge(label: item))
                    .toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.name,
  });

  final String? name;

  @override
  Widget build(BuildContext context) {
    final trimmedName = name?.trim() ?? '';
    final initial = trimmedName.isNotEmpty
        ? trimmedName.substring(0, 1).toUpperCase()
        : null;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryBright,
            AppTheme.primary.withOpacity(0.70),
            Colors.white.withOpacity(AppTheme.isDarkMode ? 0.10 : 0.70),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accentGlow.withOpacity(0.24),
            blurRadius: 24,
            spreadRadius: -8,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.surface,
          border: Border.all(color: AppTheme.border),
        ),
        child: Center(
          child: initial == null
              ? Icon(
                  Icons.person_rounded,
                  color: AppTheme.primarySoft,
                  size: 28,
                )
              : Text(
                  initial,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                ),
        ),
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.primary.withOpacity(0.18)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _ProfileStatChip extends StatelessWidget {
  const _ProfileStatChip({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  const _ProfileOption({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.showChevron = true,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppTheme.textSecondary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  trailing!,
                  const SizedBox(width: 8),
                ],
                if (showChevron)
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppTheme.textSecondary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
