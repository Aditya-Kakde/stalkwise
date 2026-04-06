import 'package:flutter/material.dart';

import 'package:stalkwise/core/app_theme.dart';
import 'package:stalkwise/features/auth/auth_store.dart';
import 'package:stalkwise/features/transactions/add_transaction_screen.dart';
import 'package:stalkwise/features/auth/login_screen.dart';
import 'package:stalkwise/features/dashboard/dashboard_screen.dart';
import 'package:stalkwise/features/insights/insights_screen.dart';
import 'package:stalkwise/features/profile/profile_screen.dart';
import 'package:stalkwise/features/savings/savings_dashboard_screen.dart';
import 'package:stalkwise/features/transactions/transactions_screen.dart';

class AppShellScreen extends StatefulWidget {
  const AppShellScreen({super.key});

  @override
  State<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends State<AppShellScreen> {
  int _currentIndex = 0;

  static const _destinations = [
    _NavItem(
      icon: Icons.home_rounded,
      selectedIcon: Icons.home_filled,
      label: 'Home',
    ),
    _NavItem(
      icon: Icons.insights_rounded,
      selectedIcon: Icons.insights_rounded,
      label: 'Insights',
    ),
    _NavItem(
      icon: Icons.savings_outlined,
      selectedIcon: Icons.savings_rounded,
      label: 'Savings',
    ),
    _NavItem(
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screens = [
      DashboardScreen(
        onNavigateToTab: (index) {
          if (index == 3) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const TransactionsScreen(),
              ),
            );
            return;
          }

          final targetIndex = switch (index) {
            0 => 0,
            1 => 1,
            2 => 2,
            4 => 3,
            _ => _currentIndex,
          };
          setState(() => _currentIndex = targetIndex);
        },
      ),
      const InsightsScreen(),
      const SavingsDashboardScreen(),
      const ProfileScreen(),
    ];

    return AnimatedBuilder(
      animation: AuthStore.instance,
      builder: (context, child) {
        if (!AuthStore.instance.isAuthenticated) {
          return const LoginScreen();
        }

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: IndexedStack(
            index: _currentIndex,
            children: screens,
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          floatingActionButton: _AddTransactionFab(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AddTransactionScreen(),
                ),
              );
            },
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            child: BottomAppBar(
              color: AppTheme.card.withOpacity(0.94),
              padding: EdgeInsets.zero,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              shape: const CircularNotchedRectangle(),
              notchMargin: 8,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: AppTheme.radius(),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                  boxShadow: AppTheme.depthShadow(highlighted: true),
                ),
                child: SizedBox(
                  height: 82,
                  child: Row(
                    children: [
                      Expanded(
                        child: _BottomNavButton(
                          item: _destinations[0],
                          selected: _currentIndex == 0,
                          onTap: () => setState(() => _currentIndex = 0),
                          theme: theme,
                        ),
                      ),
                      Expanded(
                        child: _BottomNavButton(
                          item: _destinations[1],
                          selected: _currentIndex == 1,
                          onTap: () => setState(() => _currentIndex = 1),
                          theme: theme,
                        ),
                      ),
                      const SizedBox(width: 76),
                      Expanded(
                        child: _BottomNavButton(
                          item: _destinations[2],
                          selected: _currentIndex == 2,
                          onTap: () => setState(() => _currentIndex = 2),
                          theme: theme,
                        ),
                      ),
                      Expanded(
                        child: _BottomNavButton(
                          item: _destinations[3],
                          selected: _currentIndex == 3,
                          onTap: () => setState(() => _currentIndex = 3),
                          theme: theme,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class _BottomNavButton extends StatelessWidget {
  const _BottomNavButton({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.theme,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppTheme.radius(AppTheme.radiusSmall),
        splashColor: AppTheme.primary.withOpacity(0.10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: selected
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppTheme.primary.withOpacity(0.22),
                            AppTheme.secondaryAccent.withOpacity(0.10),
                          ],
                        )
                      : null,
                  color: selected
                      ? null
                      : Colors.transparent,
                  borderRadius: AppTheme.radius(AppTheme.radiusSmall - 2),
                  border: Border.all(
                    color: selected
                        ? AppTheme.primary.withOpacity(0.16)
                        : Colors.transparent,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: AppTheme.accentGlow.withOpacity(0.14),
                            blurRadius: 14,
                            spreadRadius: -8,
                            offset: const Offset(0, 8),
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  selected ? item.selectedIcon : item.icon,
                  color: selected ? AppTheme.primary : AppTheme.textSecondary,
                  size: 22,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: selected ? AppTheme.primary : AppTheme.textSecondary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddTransactionFab extends StatefulWidget {
  const _AddTransactionFab({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  State<_AddTransactionFab> createState() => _AddTransactionFabState();
}

class _AddTransactionFabState extends State<_AddTransactionFab> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) {
      return;
    }
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutBack,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryBright.withOpacity(0.30),
                blurRadius: 24,
                spreadRadius: -8,
                offset: const Offset(0, 12),
              ),
              BoxShadow(
                color: AppTheme.secondaryAccent.withOpacity(0.18),
                blurRadius: 28,
                spreadRadius: -12,
                offset: const Offset(0, 14),
              ),
              ...AppTheme.depthShadow(),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: Ink(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1EDC8B),
                    Color(0xFF179F77),
                    Color(0xFF2E8CF0),
                  ],
                ),
              ),
              child: InkWell(
                onTap: widget.onTap,
                customBorder: const CircleBorder(),
                splashColor: Colors.white.withOpacity(0.18),
                highlightColor: Colors.white.withOpacity(0.08),
                child: const Center(
                  child: Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
