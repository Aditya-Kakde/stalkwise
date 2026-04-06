import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:stalkwise/core/app_theme.dart';
import 'package:stalkwise/features/insights/insights_engine.dart';
import 'package:stalkwise/features/savings/create_goal_screen.dart';
import 'package:stalkwise/features/shared/retention_widgets.dart';
import 'package:stalkwise/features/transactions/add_transaction_screen.dart';
import 'package:stalkwise/features/transactions/transaction_data.dart';
import 'package:stalkwise/models/insights_view_model.dart';
import 'package:stalkwise/providers/insights_provider.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  void _openAddTransaction(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AddTransactionScreen(),
      ),
    );
  }

  void _openCreateGoal(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CreateGoalScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Consumer<InsightsProvider>(
        builder: (context, insightsProvider, _) {
          if (insightsProvider.isLoading) {
            return _buildLoadingState(context);
          }

          if (insightsProvider.error != null) {
            return _buildErrorState(
              context,
              onRetry: () {
                insightsProvider.refresh();
              },
            );
          }

          final data = insightsProvider.data;
          if (data == null || data.isEmpty) {
            return _buildEmptyState(
              context,
              onAddTransaction: () => _openAddTransaction(context),
              onCreateGoal: () => _openCreateGoal(context),
            );
          }

          return _buildSuccessState(
            data,
            selectedRange: insightsProvider.selectedRange,
            onRangeChanged: insightsProvider.setSelectedRange,
            onPrimaryTap: () => _openAddTransaction(context),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: const [
              _PageHeader(),
              SizedBox(height: 16),
              _LoadingCard(height: 176),
              SizedBox(height: 16),
              _LoadingCard(height: 136),
              SizedBox(height: 16),
              _LoadingCard(height: 220),
              SizedBox(height: 16),
              _LoadingCard(height: 180),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(
    BuildContext context, {
    required VoidCallback onRetry,
  }) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Insights',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Unable to load insights',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Try again to refresh your savings, spending, and safe-to-save guidance.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: onRetry,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context, {
    required VoidCallback onAddTransaction,
    required VoidCallback onCreateGoal,
  }) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Insights',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No insights yet',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add a few income and expense transactions to unlock savings rate, safe-to-save, and spending insights.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: onAddTransaction,
                          child: const Text('Add transaction'),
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
                          child: const Text('Create goal'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessState(
    InsightsViewModel data, {
    required InsightsRange selectedRange,
    required ValueChanged<InsightsRange> onRangeChanged,
    required VoidCallback onPrimaryTap,
  }) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      _PageHeader(
                        selectedRange: selectedRange,
                        onRangeChanged: onRangeChanged,
                      ),
                      const SizedBox(height: 16),
                      _KeyInsightCard(
                        data: data,
                        onPrimaryTap: onPrimaryTap,
                      ),
                      const SizedBox(height: 12),
                      _WeekComparisonCard(
                        comparison: data.weeklyComparison,
                      ),
                      const SizedBox(height: 16),
                      const _SectionTitle(
                        title: 'Spending flow',
                        subtitle: 'Follow how income moves into expenses, recurring leaks, and savings.',
                      ),
                      const SizedBox(height: 8),
                      _SpendingFlowCard(
                        data: data,
                      ),
                      const SizedBox(height: 16),
                      HeatmapWidget(
                        entries: data.heatmap,
                      ),
                      const SizedBox(height: 12),
                      _RoundUpSimulationCard(
                        roundUp: data.roundUp,
                        gamification: data.gamification,
                      ),
                      const SizedBox(height: 16),
                      const _SectionTitle(
                        title: 'Smart signals',
                        subtitle: 'Actionable retention features that tell you what to save, cut, and reinforce.',
                      ),
                      const SizedBox(height: 8),
                      _SubscriptionRadarCard(
                        subscriptions: data.subscriptions,
                      ),
                      const SizedBox(height: 12),
                      _SpendingMoodCard(
                        mood: data.mood,
                      ),
                      const SizedBox(height: 12),
                      _MarketSignalsCard(
                        safeToSave: data.safeToSave,
                        peerComparison: data.peerComparison,
                        alerts: data.alerts,
                      ),
                      const SizedBox(height: 16),
                      const _SectionTitle(
                        title: 'Smart insights',
                        subtitle: 'Short, readable prompts you can act on immediately.',
                      ),
                      const SizedBox(height: 8),
                      _SmartInsightsCard(items: data.smartInsights),
                    ],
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

class _PageHeader extends StatelessWidget {
  const _PageHeader({
    this.selectedRange,
    this.onRangeChanged,
  });

  final InsightsRange? selectedRange;
  final ValueChanged<InsightsRange>? onRangeChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;
        return Column(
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
                        'Insights',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your savings and spending story, laid out clearly.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (selectedRange != null && onRangeChanged != null) ...[
              SizedBox(height: compact ? 12 : 16),
              _RangeToggle(
                selectedRange: selectedRange!,
                onRangeChanged: onRangeChanged!,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _RangeToggle extends StatelessWidget {
  const _RangeToggle({
    required this.selectedRange,
    required this.onRangeChanged,
  });

  final InsightsRange selectedRange;
  final ValueChanged<InsightsRange> onRangeChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _RangeChip(
            label: 'Week',
            selected: selectedRange == InsightsRange.week,
            onTap: () => onRangeChanged(InsightsRange.week),
          ),
          const SizedBox(width: 4),
          _RangeChip(
            label: 'Month',
            selected: selectedRange == InsightsRange.month,
            onTap: () => onRangeChanged(InsightsRange.month),
          ),
        ],
      ),
    );
  }
}

class _RangeChip extends StatelessWidget {
  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.cardElevated : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _KeyInsightCard extends StatelessWidget {
  const _KeyInsightCard({
    required this.data,
    required this.onPrimaryTap,
  });

  final InsightsViewModel data;
  final VoidCallback onPrimaryTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final savingsRate =
        data.summary.savingsRatePercent.clamp(0, 999).toStringAsFixed(0);

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Key insight',
                style: theme.textTheme.labelLarge?.copyWith(
                      color: AppTheme.primaryBright,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const Spacer(),
              Text(
                data.rangeLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Safe to save',
            style: theme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            formatCurrency(data.safeToSave.safeToSave),
            style: theme.textTheme.headlineMedium?.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Savings rate $savingsRate%',
            style: theme.textTheme.titleMedium?.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            data.keyMessage,
            style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 360;
              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton(
                      onPressed: onPrimaryTap,
                      child: Text(
                        'Add transaction',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: onPrimaryTap,
                      child: Text(
                        'Add transaction',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SpendingFlowCard extends StatelessWidget {
  const _SpendingFlowCard({
    required this.data,
  });

  final InsightsViewModel data;

  @override
  Widget build(BuildContext context) {
    final items = [
      _MetricTileData(
        label: 'Income',
        value: formatCurrency(data.summary.income),
        tone: AppTheme.income,
      ),
      _MetricTileData(
        label: 'Expense',
        value: formatCurrency(data.summary.expenses),
        tone: AppTheme.expense,
      ),
      _MetricTileData(
        label: 'Safe to save',
        value: formatCurrency(data.safeToSave.safeToSave),
        tone: AppTheme.textPrimary,
        helper: data.safeToSave.estimatedUpcomingExpenses > 0
            ? '${formatCurrency(data.safeToSave.estimatedUpcomingExpenses)} upcoming'
            : null,
      ),
    ];

    return _SectionCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final canUseRow = constraints.maxWidth >= 300;
          final metrics = canUseRow
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var index = 0; index < items.length; index++) ...[
                      Expanded(child: _MetricTile(data: items[index])),
                      if (index != items.length - 1) const SizedBox(width: 8),
                    ],
                  ],
                )
              : Column(
                  children: [
                    for (var index = 0; index < items.length; index++) ...[
                      _MetricTile(data: items[index]),
                      if (index != items.length - 1) const SizedBox(height: 8),
                    ],
                  ],
                );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              metrics,
              const SizedBox(height: 14),
              _FlowSegments(
                spendingFlow: data.spendingFlow,
                safeToSave: data.safeToSave,
              ),
              if (data.spendingFlow.recurringLeaks.isNotEmpty) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: data.spendingFlow.recurringLeaks.map((leak) {
                    return _LeakChip(
                      label:
                          '${leak.title} ${formatCurrency(leak.averageAmount)}',
                    );
                  }).toList(),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _WeekComparisonCard extends StatelessWidget {
  const _WeekComparisonCard({
    required this.comparison,
  });

  final WeeklySpendingComparisonSnapshot comparison;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone =
        comparison.isWorse ? AppTheme.expense : AppTheme.primary;
    final directionText = comparison.deltaPercent > 0
        ? 'more'
        : comparison.deltaPercent < 0
            ? 'less'
            : 'the same as';
    final headline = comparison.hasData
        ? comparison.deltaPercent == 0
            ? "You're spending the same as last week"
            : "You're spending ${comparison.absolutePercent}% $directionText than last week"
        : 'Add a few transactions to compare this week with last week';

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'This Week vs Last Week',
                style: theme.textTheme.titleMedium?.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const Spacer(),
              if (comparison.hasData)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: tone.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: tone.withOpacity(0.22)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        comparison.isWorse
                            ? Icons.trending_up_rounded
                            : Icons.trending_down_rounded,
                        size: 16,
                        color: tone,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        comparison.deltaPercent == 0
                            ? '0%'
                            : '${comparison.absolutePercent}%',
                        style: theme.textTheme.labelLarge?.copyWith(
                              color: tone,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            headline,
            style: theme.textTheme.bodyMedium?.copyWith(
                  color: comparison.hasData ? tone : AppTheme.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _WeekComparisonMetric(
                  label: 'This week',
                  value: formatCurrency(comparison.thisWeekTotal),
                  tone: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _WeekComparisonMetric(
                  label: 'Last week',
                  value: formatCurrency(comparison.lastWeekTotal),
                  tone: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekComparisonMetric extends StatelessWidget {
  const _WeekComparisonMetric({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final String value;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: tone,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _MetricTileData {
  const _MetricTileData({
    required this.label,
    required this.value,
    required this.tone,
    this.helper,
  });

  final String label;
  final String value;
  final Color tone;
  final String? helper;
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.data,
  });

  final _MetricTileData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            data.value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: data.tone,
                  fontWeight: FontWeight.w800,
                ),
          ),
          if (data.helper != null) ...[
            const SizedBox(height: 4),
            Text(
              data.helper!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textMuted,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FlowSegments extends StatelessWidget {
  const _FlowSegments({
    required this.spendingFlow,
    required this.safeToSave,
  });

  final SpendingFlowSnapshot spendingFlow;
  final SafeToSaveSnapshot safeToSave;

  @override
  Widget build(BuildContext context) {
    final totalIncome = math.max(spendingFlow.income, 1.0);
    final savingsShare =
        ((safeToSave.safeToSave / totalIncome).clamp(0.0, 1.0) as num)
            .toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Flow map',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 14,
            child: Row(
              children: [
                for (final segment in spendingFlow.categories) ...[
                  if (segment.share > 0)
                    Expanded(
                      flex: (((segment.share * 100).round()).clamp(1, 1000)
                              as num)
                          .toInt(),
                      child: Container(
                        color: segment.highlight
                            ? const Color(0xFFDE6A6A)
                            : AppTheme.primary.withOpacity(0.88),
                      ),
                    ),
                ],
                if (savingsShare > 0)
                  Expanded(
                    flex: (((savingsShare * 100).round()).clamp(1, 1000)
                            as num)
                        .toInt(),
                    child: Container(color: AppTheme.income),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Column(
          children: spendingFlow.categories.map((segment) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: segment.highlight
                          ? const Color(0xFFDE6A6A)
                          : AppTheme.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      segment.label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  Text(
                    formatCurrency(segment.amount),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _LeakChip extends StatelessWidget {
  const _LeakChip({
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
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

class _RoundUpSimulationCard extends StatelessWidget {
  const _RoundUpSimulationCard({
    required this.roundUp,
    required this.gamification,
  });

  final RoundUpSimulationSnapshot roundUp;
  final GamificationSnapshot gamification;

  @override
  Widget build(BuildContext context) {
    final progress =
        ((roundUp.totalRoundUp / 500).clamp(0.0, 1.0) as num).toDouble();

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Round-up simulation',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'You could have saved ${formatCurrency(roundUp.totalRoundUp)} this period by rounding up ${roundUp.eligibleTransactions} transactions.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: AppTheme.surface,
            color: AppTheme.primary,
          ),
          const SizedBox(height: 10),
          Text(
            'That pace projects to ${formatCurrency(roundUp.projectedAnnualSavings)} a year and keeps your streak moving toward ${gamification.nextMilestone} days.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _SubscriptionRadarCard extends StatelessWidget {
  const _SubscriptionRadarCard({
    required this.subscriptions,
  });

  final SubscriptionRadarSnapshot subscriptions;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Subscription radar',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            subscriptions.count == 0
                ? 'No recurring subscriptions detected yet.'
                : 'You have ${subscriptions.count} repeated charges worth about ${formatCurrency(subscriptions.monthlyCommitment)} per cycle.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (subscriptions.items.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...subscriptions.items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    Text(
                      formatCurrency(item.averageAmount),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: item.flaggedUnused
                                ? const Color(0xFFF3A15D)
                                : AppTheme.textSecondary,
                          ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _SpendingMoodCard extends StatelessWidget {
  const _SpendingMoodCard({
    required this.mood,
  });

  final SpendingMoodSnapshot mood;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Happy vs sad spending',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            mood.total == 0
                ? 'Tag transactions as happy, neutral, or regret to unlock behavior insights.'
                : '${mood.regretPercent.round()}% of tagged spend is low-value regret spending.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          _MoodRow(
            label: 'Happy',
            value: mood.happyPercent,
            color: AppTheme.income,
          ),
          const SizedBox(height: 8),
          _MoodRow(
            label: 'Neutral',
            value: mood.neutralPercent,
            color: AppTheme.textSecondary,
          ),
          const SizedBox(height: 8),
          _MoodRow(
            label: 'Regret',
            value: mood.regretPercent,
            color: AppTheme.expense,
          ),
        ],
      ),
    );
  }
}

class _MoodRow extends StatelessWidget {
  const _MoodRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 58,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ((value / 100).clamp(0.0, 1.0) as num).toDouble(),
              minHeight: 8,
              backgroundColor: AppTheme.surface,
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '${value.round()}%',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

class _MarketSignalsCard extends StatelessWidget {
  const _MarketSignalsCard({
    required this.safeToSave,
    required this.peerComparison,
    required this.alerts,
  });

  final SafeToSaveSnapshot safeToSave;
  final PeerComparisonInsight? peerComparison;
  final List<PriceDropAlert> alerts;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Market signals',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Safe-to-save remains ${formatCurrency(safeToSave.safeToSave)} after reserving ${formatCurrency(safeToSave.estimatedUpcomingExpenses)} for upcoming spend.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (peerComparison != null) ...[
            const SizedBox(height: 12),
            Text(
              "Peer comparison: ${peerComparison!.deltaPercent.abs()}% ${peerComparison!.deltaPercent >= 0 ? 'more' : 'less'} on ${peerComparison!.category.toLowerCase()} than benchmark users.",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
          if (alerts.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...alerts.map((alert) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${alert.title} may have dropped by ${formatCurrency(alert.savingsAmount)}.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _SmartInsightsCard extends StatelessWidget {
  const _SmartInsightsCard({
    required this.items,
  });

  final List<SmartInsightItem> items;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: items.isEmpty
          ? Text(
              'No smart insights yet. Add more activity to unlock recommendations.',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          : Column(
              children: [
                for (var index = 0; index < items.length; index++) ...[
                  _SmartInsightRow(item: items[index]),
                  if (index != items.length - 1) ...[
                    const SizedBox(height: 12),
                    Divider(color: AppTheme.border, height: 1),
                    const SizedBox(height: 12),
                  ],
                ],
              ],
            ),
    );
  }
}

class _SmartInsightRow extends StatelessWidget {
  const _SmartInsightRow({
    required this.item,
  });

  final SmartInsightItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _toneColor(item.tone).withOpacity(0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            item.icon,
            color: _toneColor(item.tone),
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                item.body,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _toneColor(SmartInsightTone tone) {
    return switch (tone) {
      SmartInsightTone.positive => AppTheme.primary,
      SmartInsightTone.neutral => AppTheme.textSecondary,
      SmartInsightTone.warning => const Color(0xFFF3A15D),
    };
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 24,
            spreadRadius: -16,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard({
    required this.height,
  });

  final double height;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: SizedBox(
        height: height,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(height: 12),
              Text(
                'Loading insights...',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
