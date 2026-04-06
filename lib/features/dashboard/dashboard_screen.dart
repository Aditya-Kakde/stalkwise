import 'dart:ui';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:stalkwise/core/app_theme.dart';
import 'package:stalkwise/features/insights/insights_engine.dart';
import 'package:stalkwise/features/insights/insights_screen.dart';
import 'package:stalkwise/features/savings/create_goal_screen.dart';
import 'package:stalkwise/features/savings/savings_dashboard_screen.dart';
import 'package:stalkwise/features/savings/savings_store.dart';
import 'package:stalkwise/features/shared/feature_discovery_store.dart';
import 'package:stalkwise/features/shared/retention_widgets.dart';
import 'package:stalkwise/features/transactions/add_transaction_screen.dart';
import 'package:stalkwise/features/transactions/transaction_data.dart';
import 'package:stalkwise/features/transactions/transactions_screen.dart';
import 'package:stalkwise/providers/app_settings_provider.dart';

/// Mobile-first dashboard: vertical stack, max phone width, no business logic.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.onNavigateToTab,
  });

  final ValueChanged<int>? onNavigateToTab;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

enum _ChartRange { week, month }

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  static const double _maxContentWidth = 420;
  static const double _pad = 18;
  static const double _sectionGap = 28;

  static const double _radiusHero = 30;
  static const double _radiusCard = 26;
  static const double _radiusTile = 24;

  late final AnimationController _entrance;
  late final AnimationController _breath;
  late final Animation<double> _breathScale;
  bool _showBalance = true;
  int _activeActionIndex = 0;
  _ChartRange _selectedRange = _ChartRange.week;

  @override
  void initState() {
    super.initState();
    FeatureDiscoveryStore.instance.initialize();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat(reverse: true);
    _breathScale = Tween<double>(begin: 1.0, end: 1.006).animate(
      CurvedAnimation(parent: _breath, curve: Curves.easeInOut),
    );
    _entrance.forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    _breath.dispose();
    super.dispose();
  }

  Animation<double> _fade(Interval range) =>
      CurvedAnimation(parent: _entrance, curve: range);

  Animation<Offset> _slideUp(Interval range, {double dy = 0.14}) {
    return Tween<Offset>(
      begin: Offset(0, dy),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entrance, curve: range));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final transactionCount = TransactionStore.instance.transactions.length;
    final hasTransactions = transactionCount > 0;
    final hasEnoughInsightsData = transactionCount >= 3;
    final hasGoals = SavingsStore.instance.goals.isNotEmpty;
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width < 360 ? 14.0 : _pad;
    final compact = width < 360;
    final sectionGap = compact ? 20.0 : _sectionGap;

    final labelFade = _fade(const Interval(0.02, 0.22, curve: Curves.easeOut));
    final balanceFade = _fade(const Interval(0.05, 0.30, curve: Curves.easeOut));
    final balanceScale = Tween<double>(begin: 0.93, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.05, 0.30, curve: Curves.easeOutCubic),
      ),
    );
    final trendFade = _fade(const Interval(0.12, 0.36, curve: Curves.easeOut));
    final trendSlide =
        _slideUp(const Interval(0.12, 0.36, curve: Curves.easeOutCubic));

    final insightFade = _fade(const Interval(0.16, 0.38, curve: Curves.easeOut));
    final insightSlide =
        _slideUp(const Interval(0.16, 0.38, curve: Curves.easeOutCubic));

    final metricsFade = _fade(const Interval(0.22, 0.44, curve: Curves.easeOut));
    final metricsSlide =
        _slideUp(const Interval(0.22, 0.44, curve: Curves.easeOutCubic));

    final chartFade = _fade(const Interval(0.34, 0.58, curve: Curves.easeOut));
    final chartSlide =
        _slideUp(const Interval(0.34, 0.58, curve: Curves.easeOutCubic));

    final barGrow = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.40, 0.64, curve: Curves.easeOutCubic),
      ),
    );

    final goalFade = _fade(const Interval(0.48, 0.70, curve: Curves.easeOut));
    final goalSlide =
        _slideUp(const Interval(0.48, 0.70, curve: Curves.easeOutCubic));

    final recentTitleFade =
        _fade(const Interval(0.56, 0.76, curve: Curves.easeOut));

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                compact ? 16 : 20,
                horizontalPadding,
                compact ? 28 : 32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Hello',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Here's your money at a glance",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                  SizedBox(height: sectionGap),
                  AnimatedBuilder(
                    animation: Listenable.merge([
                      _entrance,
                      _breath,
                      TransactionStore.instance,
                    ]),
                    builder: (context, _) {
                      return Transform.scale(
                        scale: _breathScale.value,
                        alignment: Alignment.center,
                        child: _BalanceCard(
                          theme: theme,
                          compact: compact,
                          radius: _radiusHero,
                          showBalance: _showBalance,
                          onToggleBalance: () {
                            setState(() => _showBalance = !_showBalance);
                          },
                          labelFade: labelFade,
                          balanceFade: balanceFade,
                          balanceScale: balanceScale,
                          trendFade: trendFade,
                          trendSlide: trendSlide,
                        ),
                      );
                    },
                  ),
                  SizedBox(height: compact ? 18 : 20),
                  FadeTransition(
                    opacity: trendFade,
                    child: SlideTransition(
                      position: trendSlide,
                      child: _HomeGuidancePanel(
                        onCreateGoal: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CreateGoalScreen(),
                            ),
                          );
                        },
                        onViewInsights: () {
                          if (widget.onNavigateToTab != null) {
                            widget.onNavigateToTab!(1);
                            return;
                          }
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const InsightsScreen(),
                            ),
                          );
                        },
                        onStartSaving: () {
                          if (widget.onNavigateToTab != null) {
                            widget.onNavigateToTab!(2);
                            return;
                          }
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SavingsDashboardScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: compact ? 18 : 20),
                  AnimatedBuilder(
                    animation: FeatureDiscoveryStore.instance,
                    builder: (context, _) {
                      return _FeatureDiscoveryArea(
                        hasTransactions: hasTransactions,
                        hasGoals: hasGoals,
                        onAddTransaction: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const AddTransactionScreen(),
                            ),
                          );
                        },
                        onViewInsights: () {
                          if (widget.onNavigateToTab != null) {
                            widget.onNavigateToTab!(1);
                            return;
                          }
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const InsightsScreen(),
                            ),
                          );
                        },
                        onCreateGoal: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CreateGoalScreen(),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  if (!hasTransactions) ...[
                    SizedBox(height: compact ? 18 : 20),
                    _HomeEmptyState(
                      onAddTransaction: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AddTransactionScreen(),
                          ),
                        );
                      },
                      onCreateGoal: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const CreateGoalScreen(),
                          ),
                        );
                      },
                    ),
                  ] else ...[
                    SizedBox(height: compact ? 18 : 20),
                    _FeatureCalloutRow(
                      onCreateGoal: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const CreateGoalScreen(),
                          ),
                        );
                      },
                      onViewInsights: () {
                        if (widget.onNavigateToTab != null) {
                          widget.onNavigateToTab!(1);
                          return;
                        }
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const InsightsScreen(),
                          ),
                        );
                      },
                      onStartSaving: () {
                        if (widget.onNavigateToTab != null) {
                          widget.onNavigateToTab!(2);
                          return;
                        }
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SavingsDashboardScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                  SizedBox(height: compact ? 18 : 20),
                  _SectionHeader(
                    title: 'Actions',
                    theme: theme,
                    scheme: scheme,
                  ),
                  const SizedBox(height: 12),
                  _QuickActionsRow(
                    compact: compact,
                    activeIndex: _activeActionIndex,
                    onSelected: (index) {
                      setState(() => _activeActionIndex = index);
                      if (index == 1 && widget.onNavigateToTab != null) {
                        widget.onNavigateToTab!(1);
                        return;
                      }

                      if (index == 2) {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const CreateGoalScreen(),
                          ),
                        );
                        return;
                      }

                      final Widget destination = switch (index) {
                        0 => const AddTransactionScreen(),
                        1 => const InsightsScreen(),
                        _ => const CreateGoalScreen(),
                      };
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => destination,
                        ),
                      );
                    },
                  ),
                  if (hasTransactions) ...[
                    SizedBox(height: sectionGap),
                    _SectionHeader(
                      title: 'Insights',
                      theme: theme,
                      scheme: scheme,
                    ),
                    const SizedBox(height: 12),
                    FadeTransition(
                      opacity: insightFade,
                      child: SlideTransition(
                        position: insightSlide,
                        child: _InsightLine(theme: theme, scheme: scheme),
                      ),
                    ),
                  ],
                  if (hasEnoughInsightsData) ...[
                    SizedBox(height: sectionGap),
                    FadeTransition(
                      opacity: metricsFade,
                      child: SlideTransition(
                        position: metricsSlide,
                        child: _IncomeExpenseRow(
                          theme: theme,
                          compact: compact,
                          radius: _radiusTile,
                        ),
                      ),
                    ),
                    SizedBox(height: sectionGap),
                    FadeTransition(
                      opacity: chartFade,
                      child: SlideTransition(
                        position: chartSlide,
                        child: _WeeklyChartPlaceholder(
                          theme: theme,
                          scheme: scheme,
                          radius: _radiusCard,
                          barGrow: barGrow,
                          selectedRange: _selectedRange,
                          onRangeChanged: (range) {
                            setState(() => _selectedRange = range);
                          },
                        ),
                      ),
                    ),
                  ],
                  if (hasGoals) ...[
                    SizedBox(height: sectionGap),
                    FadeTransition(
                      opacity: goalFade,
                      child: SlideTransition(
                        position: goalSlide,
                        child: _GoalNudge(
                          theme: theme,
                          scheme: scheme,
                          radius: _radiusCard,
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: sectionGap),
                  FadeTransition(
                    opacity: recentTitleFade,
                    child: _SectionHeader(
                      title: 'Transactions',
                      actionLabel: 'See all',
                      theme: theme,
                      scheme: scheme,
                      onActionTap: () {
                        if (widget.onNavigateToTab != null) {
                          widget.onNavigateToTab!(3);
                          return;
                        }
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const TransactionsScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: compact ? 12 : 14),
                  FadeTransition(
                    opacity: recentTitleFade,
                    child: Text(
                      'Recent activity',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  SizedBox(height: compact ? 12 : 14),
                  _RecentTransactions(
                    theme: theme,
                    scheme: scheme,
                    radius: _radiusCard,
                    entrance: _entrance,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.theme,
    required this.scheme,
    this.actionLabel,
    this.onActionTap,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final ThemeData theme;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
            letterSpacing: -0.2,
          ),
        ),
        const Spacer(),
        if (actionLabel != null)
          InkWell(
            onTap: onActionTap,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Row(
                children: [
                  Text(
                    actionLabel!,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: scheme.primary,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    required this.compact,
    required this.activeIndex,
    required this.onSelected,
  });

  final bool compact;
  final int activeIndex;
  final ValueChanged<int> onSelected;

  List<({String label, IconData icon, Color tint})> get _actions => [
    (
      label: 'Add Transaction',
      icon: Icons.add_card_rounded,
      tint: AppTheme.primary,
    ),
    (
      label: 'View Insights',
      icon: Icons.insights_rounded,
      tint: Color(0xFF5BE39A),
    ),
    (
      label: 'Set Goal',
      icon: Icons.flag_rounded,
      tint: Color(0xFF76F0B0),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      radius: 24,
      blurSigma: 14,
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 14,
        compact ? 12 : 14,
        compact ? 12 : 14,
        compact ? 12 : 14,
      ),
      child: Row(
        children: List.generate(_actions.length, (index) {
          final item = _actions[index];
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index == _actions.length - 1 ? 0 : 10),
              child: _QuickActionButton(
                label: item.label,
                icon: item.icon,
                tint: item.tint,
                compact: compact,
                selected: index == activeIndex,
                onTap: () => onSelected(index),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.label,
    required this.icon,
    required this.tint,
    required this.compact,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color tint;
  final bool compact;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _PressableScale(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 10,
              vertical: compact ? 12 : 14,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? tint.withOpacity(0.14)
                  : Colors.white.withOpacity(0.02),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: selected
                    ? tint.withOpacity(0.22)
                    : Colors.white.withOpacity(0.05),
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: tint.withOpacity(0.18),
                        blurRadius: 22,
                        spreadRadius: -10,
                        offset: const Offset(0, 14),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: compact ? 42 : 46,
                  height: compact ? 42 : 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected
                        ? tint.withOpacity(0.18)
                        : Colors.white.withOpacity(0.04),
                    border: Border.all(
                      color: selected
                          ? tint.withOpacity(0.28)
                          : Colors.white.withOpacity(0.06),
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: tint.withOpacity(0.16),
                              blurRadius: 20,
                              spreadRadius: -8,
                              offset: const Offset(0, 10),
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    icon,
                    size: compact ? 19 : 21,
                    color: selected ? tint : AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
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

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({
    required this.child,
    required this.radius,
    this.padding,
    this.blurSigma = 12,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: AppTheme.card.withOpacity(0.68),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.22),
                blurRadius: 18,
                spreadRadius: -10,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconSurfaceColor = AppTheme.highlightIconSurface;
    final iconBorderColor = AppTheme.highlightIconBorder;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconSurfaceColor,
            shape: BoxShape.circle,
            border: Border.all(color: iconBorderColor),
          ),
          child: Icon(
            icon,
            size: 18,
            color: AppTheme.highlightIconColor,
          ),
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.theme,
    required this.compact,
    required this.radius,
    required this.showBalance,
    required this.onToggleBalance,
    required this.labelFade,
    required this.balanceFade,
    required this.balanceScale,
    required this.trendFade,
    required this.trendSlide,
  });

  final ThemeData theme;
  final bool compact;
  final double radius;
  final bool showBalance;
  final VoidCallback onToggleBalance;
  final Animation<double> labelFade;
  final Animation<double> balanceFade;
  final Animation<double> balanceScale;
  final Animation<double> trendFade;
  final Animation<Offset> trendSlide;

  @override
  Widget build(BuildContext context) {
    final store = TransactionStore.instance;
    final amountColor = AppTheme.onHighlightPrimary;
    final secondaryColor = AppTheme.onHighlightSecondary;
    final currentBalance = store.availableBalance;
    final currentWeek = store.summaryForRange(
      store.currentWeekRange(DateTime.now()),
    ).balance;
    final previousWeek = store.summaryForRange(
      store.previousWeekRange(DateTime.now()),
    ).balance;
    final weeklyDeltaPercent = previousWeek == 0
        ? 0
        : (((currentWeek - previousWeek) / previousWeek.abs()) * 100).round();
    final trendLabel = previousWeek == 0
        ? (currentWeek == 0
            ? 'No posted cash flow yet this week'
            : '${currentWeek >= 0 ? '+' : '-'}${formatCurrency(currentWeek.abs())} net this week')
        : '${weeklyDeltaPercent >= 0 ? '+' : ''}$weeklyDeltaPercent% vs last week';
    final trendColor = currentWeek == 0
        ? secondaryColor
        : currentWeek >= 0
            ? AppTheme.positiveToneStrong
            : AppTheme.negativeToneStrong;

    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.heroGradient(),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: AppTheme.highlightBorder,
        ),
        boxShadow: AppTheme.depthShadow(highlighted: true),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          compact ? 20 : 24,
          compact ? 22 : 26,
          compact ? 20 : 24,
          compact ? 20 : 22,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeTransition(
              opacity: labelFade,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Available Balance',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: secondaryColor,
                            letterSpacing: 0.9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Updated just now',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: secondaryColor,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _GlassIconButton(
                    icon: showBalance
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    onTap: onToggleBalance,
                  ),
                ],
              ),
            ),
            SizedBox(height: compact ? 14 : 16),
            FadeTransition(
              opacity: balanceFade,
              child: ScaleTransition(
                scale: balanceScale,
                alignment: Alignment.centerLeft,
                child: Text(
                  showBalance
                      ? formatCurrency(currentBalance)
                      : '${AppSettingsProvider.instance.currencySymbol}****',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: amountColor,
                    fontSize: compact ? 34 : 38,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.6,
                    height: 0.98,
                  ),
                ),
              ),
            ),
            SizedBox(height: compact ? 12 : 14),
            FadeTransition(
              opacity: trendFade,
              child: SlideTransition(
                position: trendSlide,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.primary.withOpacity(0.16),
                        ),
                      ),
                      child: Icon(
                        currentWeek >= 0
                            ? Icons.trending_up_rounded
                            : Icons.trending_down_rounded,
                        size: 18,
                        color: trendColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        trendLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: trendColor,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Short, conversational insight — static copy for UI only.
class _InsightLine extends StatelessWidget {
  const _InsightLine({
    required this.theme,
    required this.scheme,
  });

  final ThemeData theme;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: TransactionStore.instance,
      builder: (context, child) {
        final store = TransactionStore.instance;
        final now = DateTime.now();
        final currentRange = store.currentWeekRange(now);
        final previousRange = store.previousWeekRange(now);
        final insights = InsightsEngine.smartInsights(
          currentItems: store.itemsInRange(currentRange),
          previousItems: store.itemsInRange(previousRange),
          periodLabel: 'week',
        );
        final topInsight = insights.first;
        final accent = switch (topInsight.tone) {
          SmartInsightTone.positive => AppTheme.income,
          SmartInsightTone.warning => const Color(0xFFFF925C),
          SmartInsightTone.neutral => scheme.primary,
        };

        return _GlassPanel(
          radius: 20,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  topInsight.icon,
                  size: 18,
                  color: accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  topInsight.body,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeGuidancePanel extends StatelessWidget {
  const _HomeGuidancePanel({
    required this.onCreateGoal,
    required this.onStartSaving,
    required this.onViewInsights,
  });

  final VoidCallback onCreateGoal;
  final VoidCallback onStartSaving;
  final VoidCallback onViewInsights;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: Listenable.merge([TransactionStore.instance, SavingsStore.instance]),
      builder: (context, child) {
        final transactionStore = TransactionStore.instance;
        final savingsStore = SavingsStore.instance;
        final now = DateTime.now();
        final monthRange = transactionStore.currentMonthRange(now);
        final monthItems = transactionStore.itemsInRange(monthRange);
        final safe = InsightsEngine.safeToSave(
          periodItems: monthItems,
          allItems: transactionStore.transactions.toList(),
          balance: transactionStore.availableBalance,
          now: now,
        );
        final recurring = InsightsEngine.subscriptionRadar(
          transactionStore.transactions.toList(),
        );
        final roundUp = InsightsEngine.roundUpSimulation(monthItems);
        final mood = InsightsEngine.spendingMood(monthItems);
        final hasGoals = savingsStore.goals.isNotEmpty;
        final streak = savingsStore.featuredGoal == null
            ? 0
            : savingsStore.currentStreak(savingsStore.featuredGoal!);

        return InsightCard(
          title: "Today's guidance",
          subtitle: 'A quick read on what you can save and what needs attention',
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppTheme.primary.withOpacity(0.18)),
            ),
            child: Text(
              formatCurrency(safe.safeToSave),
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _GuidanceChip(
                    icon: Icons.savings_rounded,
                    label: 'Safe to save ' + formatCurrency(safe.safeToSave),
                    tint: AppTheme.primary,
                  ),
                  _GuidanceChip(
                    icon: Icons.local_fire_department_rounded,
                    label: '$streak day streak',
                    tint: const Color(0xFFFF925C),
                  ),
                  _GuidanceChip(
                    icon: Icons.savings_outlined,
                    label: 'Round-up ' + formatCurrency(roundUp.totalRoundUp),
                    tint: AppTheme.primary,
                  ),
                  _GuidanceChip(
                    icon: Icons.subscriptions_rounded,
                    label: recurring.count == 0
                        ? 'No subscriptions detected'
                        : '${recurring.count} subscriptions',
                    tint: AppTheme.income,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                mood.regretAmount > 0
                    ? '${formatCurrency(mood.regretAmount)} is tagged as regret spending this month. Redirecting even part of that would protect your safe-to-save buffer.'
                    : recurring.count == 0
                        ? 'Your current month has more room for intentional saving because repeated charges are still light.'
                        : 'Recurring charges are reserving about ${formatCurrency(safe.estimatedUpcomingExpenses)}. Protect that buffer before locking away more cash.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: onViewInsights,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.primary.withOpacity(0.14),
                        foregroundColor: AppTheme.textPrimary,
                      ),
                      child: const Text('View Insights'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: hasGoals ? onStartSaving : onCreateGoal,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(hasGoals ? 'Start Saving' : 'Create Goal'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FeatureDiscoveryArea extends StatelessWidget {
  const _FeatureDiscoveryArea({
    required this.hasTransactions,
    required this.hasGoals,
    required this.onAddTransaction,
    required this.onViewInsights,
    required this.onCreateGoal,
  });

  final bool hasTransactions;
  final bool hasGoals;
  final VoidCallback onAddTransaction;
  final VoidCallback onViewInsights;
  final VoidCallback onCreateGoal;

  @override
  Widget build(BuildContext context) {
    final discovery = FeatureDiscoveryStore.instance;
    final cards = <Widget>[];

    if (discovery.showAddTransactionHint(hasTransactions: hasTransactions)) {
      cards.add(
        _HintCallout(
          title: 'Tap here to add transaction',
          body: 'Start tracking to unlock insights, safe-to-save, and smarter guidance.',
          actionLabel: 'Add Transaction',
          onAction: () async {
            await discovery.markAddTransactionHintSeen();
            onAddTransaction();
          },
          onDismiss: discovery.markAddTransactionHintSeen,
        ),
      );
    }

    if (discovery.showInsightsHint(hasTransactions: hasTransactions)) {
      cards.add(
        _HintCallout(
          title: 'View your insights here',
          body: 'Once transactions start coming in, this is where savings, spending, and patterns become clear.',
          actionLabel: 'View Insights',
          onAction: () async {
            await discovery.markInsightsHintSeen();
            onViewInsights();
          },
          onDismiss: discovery.markInsightsHintSeen,
        ),
      );
    }

    if (discovery.showGoalHint(hasGoals: hasGoals)) {
      cards.add(
        _HintCallout(
          title: 'Set your first goal',
          body: 'Create a goal to unlock streaks, progress tracking, and a clearer savings target.',
          actionLabel: 'Create Goal',
          onAction: () async {
            await discovery.markGoalHintSeen();
            onCreateGoal();
          },
          onDismiss: discovery.markGoalHintSeen,
        ),
      );
    }

    if (cards.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        for (var index = 0; index < cards.length; index++) ...[
          cards[index],
          if (index != cards.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _HintCallout extends StatelessWidget {
  const _HintCallout({
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
    required this.onDismiss,
  });

  final String title;
  final String body;
  final String actionLabel;
  final Future<void> Function() onDismiss;
  final Future<void> Function() onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: AppTheme.cardElevated,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.primary.withOpacity(0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  onDismiss();
                },
                icon: Icon(
                  Icons.close_rounded,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
          Text(
            body,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonal(
              onPressed: () {
                onAction();
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primary.withOpacity(0.14),
                foregroundColor: AppTheme.textPrimary,
              ),
              child: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeEmptyState extends StatelessWidget {
  const _HomeEmptyState({
    required this.onAddTransaction,
    required this.onCreateGoal,
  });

  final VoidCallback onAddTransaction;
  final VoidCallback onCreateGoal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Start tracking to unlock insights',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first few transactions and we will gradually unlock insights, savings guidance, and smarter recommendations.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onAddTransaction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Add Transaction'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: onCreateGoal,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textPrimary,
                    side: BorderSide(color: Colors.white.withOpacity(0.10)),
                  ),
                  child: const Text('Create Goal'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureCalloutRow extends StatelessWidget {
  const _FeatureCalloutRow({
    required this.onCreateGoal,
    required this.onStartSaving,
    required this.onViewInsights,
  });

  final VoidCallback onCreateGoal;
  final VoidCallback onStartSaving;
  final VoidCallback onViewInsights;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([TransactionStore.instance, SavingsStore.instance]),
      builder: (context, _) {
        final transactionStore = TransactionStore.instance;
        final savingsStore = SavingsStore.instance;
        final monthRange = transactionStore.currentMonthRange(DateTime.now());
        final monthItems = transactionStore.itemsInRange(monthRange);
        final safe = InsightsEngine.safeToSave(
          periodItems: monthItems,
          allItems: transactionStore.transactions.toList(),
          balance: transactionStore.availableBalance,
          now: DateTime.now(),
        );
        final hasGoals = savingsStore.goals.isNotEmpty;

        return LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 360;
            final safeCard = _FeatureCalloutCard(
              title: 'You can safely save ${formatCurrency(safe.safeToSave)} today',
              body: 'Use your current balance and expected spend to decide what can move into savings.',
              actionLabel: 'View Insights',
              onTap: onViewInsights,
            );
            final goalCard = _FeatureCalloutCard(
              title: hasGoals ? 'Keep your goal streak moving' : 'Set your first savings goal',
              body: hasGoals
                  ? 'Small, regular contributions keep momentum alive.'
                  : 'Create a goal to unlock savings streaks and habit tracking.',
              actionLabel: hasGoals ? 'Start Saving' : 'Create Goal',
              onTap: hasGoals ? onStartSaving : onCreateGoal,
            );

            if (compact) {
              return Column(
                children: [
                  safeCard,
                  const SizedBox(height: 12),
                  goalCard,
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: safeCard),
                const SizedBox(width: 12),
                Expanded(child: goalCard),
              ],
            );
          },
        );
      },
    );
  }
}

class _FeatureCalloutCard extends StatelessWidget {
  const _FeatureCalloutCard({
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onTap,
  });

  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: onTap,
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

class _GuidanceChip extends StatelessWidget {
  const _GuidanceChip({
    required this.icon,
    required this.label,
    required this.tint,
  });

  final IconData icon;
  final String label;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tint.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tint.withOpacity(0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: tint),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _IncomeExpenseRow extends StatelessWidget {
  const _IncomeExpenseRow({
    required this.theme,
    required this.compact,
    required this.radius,
  });

  final ThemeData theme;
  final bool compact;
  final double radius;

  static const _incomeBg = Color(0xFF10211A);
  static const _expenseBg = Color(0xFF241518);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: TransactionStore.instance,
      builder: (context, child) {
        final incomeFg = AppTheme.income;
        final expenseFg = AppTheme.expense;
        final store = TransactionStore.instance;
        final monthRange = store.currentMonthRange(DateTime.now());
        final income = store.totalIncome(monthRange);
        final expense = store.totalExpense(monthRange);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _SmallMetricCard(
                label: 'Income',
                value: formatTransactionAmount(income, income: true),
                theme: theme,
                background: _incomeBg,
                foreground: incomeFg,
                icon: Icons.arrow_downward_rounded,
                iconBg: incomeFg.withOpacity(0.12),
                radius: radius,
                compact: compact,
              ),
            ),
            SizedBox(width: compact ? 10 : 12),
            Expanded(
              child: _SmallMetricCard(
                label: 'Expense',
                value: formatTransactionAmount(expense, income: false),
                theme: theme,
                background: _expenseBg,
                foreground: expenseFg,
                icon: Icons.arrow_upward_rounded,
                iconBg: expenseFg.withOpacity(0.12),
                radius: radius,
                compact: compact,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SmallMetricCard extends StatelessWidget {
  const _SmallMetricCard({
    required this.label,
    required this.value,
    required this.theme,
    required this.background,
    required this.foreground,
    required this.icon,
    required this.iconBg,
    required this.radius,
    required this.compact,
  });

  final String label;
  final String value;
  final ThemeData theme;
  final Color background;
  final Color foreground;
  final IconData icon;
  final Color iconBg;
  final double radius;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return _PressableScale(
      child: Material(
        color: background,
        elevation: 0,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {},
          splashColor: foreground.withOpacity(0.08),
          highlightColor: foreground.withOpacity(0.04),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: foreground.withOpacity(0.14)),
              boxShadow: [
                BoxShadow(
                  color: foreground.withOpacity(0.12),
                  blurRadius: 24,
                  spreadRadius: -10,
                  offset: const Offset(0, 14),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.28),
                  blurRadius: 18,
                  spreadRadius: -10,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 14 : 16,
                compact ? 14 : 16,
                compact ? 14 : 16,
                compact ? 16 : 18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(compact ? 7 : 8),
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          icon,
                          size: compact ? 17 : 18,
                          color: foreground,
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                  SizedBox(height: compact ? 12 : 14),
                  Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white.withOpacity(0.70),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: foreground,
                      fontSize: compact ? 22 : 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      height: 1.05,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WeeklyChartPlaceholder extends StatelessWidget {
  const _WeeklyChartPlaceholder({
    required this.theme,
    required this.scheme,
    required this.radius,
    required this.barGrow,
    required this.selectedRange,
    required this.onRangeChanged,
  });

  final ThemeData theme;
  final ColorScheme scheme;
  final double radius;
  final Animation<double> barGrow;
  final _ChartRange selectedRange;
  final ValueChanged<_ChartRange> onRangeChanged;

  static const List<String> _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const List<String> _monthLabels = ['W1', 'W2', 'W3', 'W4', 'W5'];
  static const List<String> _weekDayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<Color> _barColors = [
    Color(0xFF6EE7B7),
    Color(0xFF34D399),
    Color(0xFF10B981),
    Color(0xFF059669),
    Color(0xFF34D399),
    Color(0xFF10B981),
    Color(0xFF6EE7B7),
  ];

  @override
  Widget build(BuildContext context) {
    const chartHeight = 140.0;

    return AnimatedBuilder(
      animation: Listenable.merge([barGrow, TransactionStore.instance]),
      builder: (context, child) {
        final grow = barGrow.value;
        final series = selectedRange == _ChartRange.week
            ? _buildWeeklySeries()
            : _buildMonthlySeries();

        return Container(
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.30),
                blurRadius: 24,
                spreadRadius: -12,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Spending Trend',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.08),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: Text(
                            selectedRange == _ChartRange.week
                                ? 'This week'
                                : 'This month',
                            key: ValueKey(selectedRange),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _ChartRangeTabs(
                    selectedRange: selectedRange,
                    onRangeChanged: onRangeChanged,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: chartHeight + 28,
                child: LineChart(
                  _buildChartData(
                    context: context,
                    series: series,
                    grow: grow,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.08),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  'Highest on ${series.peakLabel}',
                  key: ValueKey(series.peakLabel),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  _TrendChartSeries _buildWeeklySeries() {
    final range = TransactionStore.instance.currentWeekRange(DateTime.now());
    final amounts = List<double>.filled(_dayLabels.length, 0);

    for (final item
        in TransactionStore.instance.itemsInRange(range).where((item) => !item.income)) {
      final index = item.dateTime.weekday - 1;
      if (index >= 0 && index < amounts.length) {
        amounts[index] += item.amountValue;
      }
    }

    final values = _normalizeBuckets(amounts);
    final peakIndex = _findPeakIndex(values);
    return _TrendChartSeries(
      labels: _dayLabels,
      values: values,
      rawAmounts: amounts,
      peakIndex: peakIndex,
      peakLabel: _weekDayNames[peakIndex],
    );
  }

  _TrendChartSeries _buildMonthlySeries() {
    final range = TransactionStore.instance.currentMonthRange(DateTime.now());
    final amounts = List<double>.filled(_monthLabels.length, 0);

    for (final item
        in TransactionStore.instance.itemsInRange(range).where((item) => !item.income)) {
      final index =
          ((((item.dateTime.day - 1) ~/ 7).clamp(0, _monthLabels.length - 1)) as num)
              .toInt();
      amounts[index] += item.amountValue;
    }

    final values = _normalizeBuckets(amounts);
    final peakIndex = _findPeakIndex(values);
    return _TrendChartSeries(
      labels: _monthLabels,
      values: values,
      rawAmounts: amounts,
      peakIndex: peakIndex,
      peakLabel: 'Week ${peakIndex + 1}',
    );
  }

  List<double> _normalizeBuckets(List<double> buckets) {
    final peak = buckets.fold<double>(0, (current, next) => next > current ? next : current);
    return List.generate(buckets.length, (index) {
      if (peak == 0) {
        return 0.18;
      }
      return (((buckets[index] / peak).clamp(0.18, 0.92)) as num).toDouble();
    });
  }

  int _findPeakIndex(List<double> values) {
    var peakIndex = 0;
    var peakValue = values.first;
    for (var i = 1; i < values.length; i++) {
      if (values[i] > peakValue) {
        peakValue = values[i];
        peakIndex = i;
      }
    }
    return peakIndex;
  }

  LineChartData _buildChartData({
    required BuildContext context,
    required _TrendChartSeries series,
    required double grow,
  }) {
    final lineGradient = LinearGradient(
      colors: [
        _barColors.first,
        AppTheme.primaryBright,
        _barColors[3],
      ],
    );
    final fillGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        AppTheme.primary.withOpacity(0.24),
        AppTheme.primary.withOpacity(0.03),
      ],
    );
    final spots = List.generate(series.values.length, (index) {
      final animatedValue = ((series.values[index] * grow).clamp(0.0, 1.0) as num).toDouble();
      return FlSpot(index.toDouble(), animatedValue);
    });

    return LineChartData(
      minX: 0,
      maxX: (series.values.length - 1).toDouble(),
      minY: 0,
      maxY: 1,
      clipData: FlClipData.all(),
      borderData: FlBorderData(show: false),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 0.25,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: Colors.white.withOpacity(value == 0 ? 0.08 : 0.05),
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            getTitlesWidget: (value, meta) {
              final index = value.round();
              if (index < 0 ||
                  index >= series.labels.length ||
                  (value - index).abs() > 0.001) {
                return const SizedBox.shrink();
              }
              final isPeak = index == series.peakIndex;
              return SideTitleWidget(
                axisSide: meta.axisSide,
                space: 10,
                child: Text(
                  series.labels[index],
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isPeak ? scheme.primary : scheme.onSurfaceVariant,
                    fontWeight: isPeak ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              );
            },
          ),
        ),
      ),
      lineTouchData: LineTouchData(
        enabled: true,
        handleBuiltInTouches: true,
        getTouchedSpotIndicator: (barData, spotIndexes) {
          return spotIndexes.map((spotIndex) {
            return TouchedSpotIndicatorData(
              FlLine(
                color: AppTheme.primary.withOpacity(0.18),
                strokeWidth: 1.2,
              ),
              FlDotData(
                getDotPainter: (spot, percent, bar, index) {
                  return FlDotCirclePainter(
                    radius: 5,
                    color: AppTheme.card,
                    strokeWidth: 2.5,
                    strokeColor: AppTheme.primaryBright,
                  );
                },
              ),
            );
          }).toList();
        },
        touchTooltipData: LineTouchTooltipData(
          tooltipBgColor: AppTheme.card.withOpacity(0.96),
          tooltipRoundedRadius: 14,
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              final index = spot.x.round();
              return LineTooltipItem(
                '${series.labels[index]}\n${formatCurrency(series.rawAmounts[index])}',
                theme.textTheme.labelMedium?.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w800,
                    ) ??
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
              );
            }).toList();
          },
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          curveSmoothness: 0.32,
          preventCurveOverShooting: true,
          gradient: lineGradient,
          barWidth: 4,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            checkToShowDot: (spot, barData) => spot.x.round() == series.peakIndex,
            getDotPainter: (spot, percent, bar, index) {
              return FlDotCirclePainter(
                radius: 4.5,
                color: AppTheme.primaryBright,
                strokeWidth: 2.5,
                strokeColor: AppTheme.card,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: fillGradient,
          ),
        ),
      ],
    );
  }
}

class _TrendChartSeries {
  const _TrendChartSeries({
    required this.labels,
    required this.values,
    required this.rawAmounts,
    required this.peakIndex,
    required this.peakLabel,
  });

  final List<String> labels;
  final List<double> values;
  final List<double> rawAmounts;
  final int peakIndex;
  final String peakLabel;
}

class _ChartRangeTabs extends StatelessWidget {
  const _ChartRangeTabs({
    required this.selectedRange,
    required this.onRangeChanged,
  });

  final _ChartRange selectedRange;
  final ValueChanged<_ChartRange> onRangeChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ChartTab(
            label: 'Week',
            selected: selectedRange == _ChartRange.week,
            onTap: () => onRangeChanged(_ChartRange.week),
          ),
          const SizedBox(width: 6),
          _ChartTab(
            label: 'Month',
            selected: selectedRange == _ChartRange.month,
            onTap: () => onRangeChanged(_ChartRange.month),
          ),
        ],
      ),
    );
  }
}

class _ChartTab extends StatelessWidget {
  const _ChartTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.primary.withOpacity(0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? AppTheme.primary.withOpacity(0.24)
                  : Colors.transparent,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.16),
                      blurRadius: 16,
                      spreadRadius: -10,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalNudge extends StatelessWidget {
  const _GoalNudge({
    required this.theme,
    required this.scheme,
    required this.radius,
  });

  final ThemeData theme;
  final ColorScheme scheme;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: SavingsStore.instance,
      builder: (context, child) {
        final store = SavingsStore.instance;
        final goal = store.featuredGoal;
        final saved = goal == null ? 0.0 : store.totalSaved(goal);
        final goalAmount = goal?.targetAmount ?? 0.0;
        final progress = goal == null ? 0.0 : store.progress(goal);
        final progressPercent = (progress * 100).round();
        final streak = goal == null ? 0 : store.currentStreak(goal);
        final levelLabel = goal == null ? 'Level 1' : store.levelLabel(goal);

        return Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          decoration: BoxDecoration(
            gradient: AppTheme.heroGradient(),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: AppTheme.highlightBorder,
            ),
            boxShadow: AppTheme.depthShadow(highlighted: true),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      goal == null ? 'Savings habit' : goal.title,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '$progressPercent%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor: Colors.white.withOpacity(0.08),
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                goal == null
                    ? 'Create a savings goal to unlock streaks, progress tracking, and habit nudges.'
                    : '${formatCurrency(saved)} saved out of ${formatCurrency(goalAmount)}. ${store.frequencyLabel(goal.frequency)} cadence with a $levelLabel track.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              if (goal != null) ...[
                const SizedBox(height: 10),
                Text(
                  'Current streak: $streak',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _RecentTransactions extends StatelessWidget {
  const _RecentTransactions({
    required this.theme,
    required this.scheme,
    required this.radius,
    required this.entrance,
  });

  final ThemeData theme;
  final ColorScheme scheme;
  final double radius;
  final AnimationController entrance;

  Animation<double> _rowFade(int index) => CurvedAnimation(
        parent: entrance,
        curve: Interval(
          0.60 + index * 0.055,
          0.82 + index * 0.045,
          curve: Curves.easeOut,
        ),
      );

  Animation<Offset> _rowSlide(int index) => Tween<Offset>(
        begin: const Offset(0, 0.1),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: entrance,
          curve: Interval(
            0.60 + index * 0.055,
            0.82 + index * 0.045,
            curve: Curves.easeOutCubic,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: TransactionStore.instance,
      builder: (context, child) {
        final incomeAmt = AppTheme.income;
        final expenseAmt = AppTheme.expense;
        final recentTransactions =
            TransactionStore.instance.transactions.take(4).toList();

        return Container(
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.28),
                blurRadius: 24,
                spreadRadius: -12,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Column(
            children: [
              for (var i = 0; i < recentTransactions.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    indent: 72,
                    color: Color(0xFF1B2522),
                  ),
                FadeTransition(
                  opacity: _rowFade(i),
                  child: SlideTransition(
                    position: _rowSlide(i),
                    child: _TransactionRow(
                      title: recentTransactions[i].title,
                      subtitle:
                          '${recentTransactions[i].category} • ${_formatDashboardTransactionTime(recentTransactions[i].dateTime)}',
                      amount: recentTransactions[i].amount,
                      icon: recentTransactions[i].icon,
                      income: recentTransactions[i].income,
                      theme: theme,
                      scheme: scheme,
                      amountColor:
                          recentTransactions[i].income ? incomeAmt : expenseAmt,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

String _formatDashboardTransactionTime(DateTime value) {
  final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
  final minute = value.minute.toString().padLeft(2, '0');
  final suffix = value.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $suffix';
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.icon,
    required this.income,
    required this.theme,
    required this.scheme,
    required this.amountColor,
  });

  final String title;
  final String subtitle;
  final String amount;
  final IconData icon;
  final bool income;
  final ThemeData theme;
  final ColorScheme scheme;
  final Color amountColor;

  @override
  Widget build(BuildContext context) {
    return _PressableScale(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          splashColor: AppTheme.primary.withOpacity(0.06),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: income
                        ? AppTheme.income.withOpacity(0.14)
                        : AppTheme.expense.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: (income ? AppTheme.income : AppTheme.expense)
                          .withOpacity(0.12),
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: income
                        ? AppTheme.income
                        : AppTheme.expense,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  amount,
                  textAlign: TextAlign.right,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: amountColor,
                    letterSpacing: -0.2,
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

/// Subtle press: scale down, ease back — keeps InkWell inside for ripple.
class _PressableScale extends StatefulWidget {
  const _PressableScale({required this.child});

  final Widget child;

  @override
  State<_PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<_PressableScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}


