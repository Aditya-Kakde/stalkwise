import 'package:flutter/material.dart';

import 'package:stalkwise/core/app_theme.dart';
import 'package:stalkwise/features/insights/insights_engine.dart';
import 'package:stalkwise/features/savings/add_savings_sheet.dart';
import 'package:stalkwise/features/savings/create_goal_screen.dart';
import 'package:stalkwise/features/savings/goal_detail_screen.dart';
import 'package:stalkwise/features/savings/savings_models.dart';
import 'package:stalkwise/features/savings/savings_store.dart';
import 'package:stalkwise/features/shared/retention_widgets.dart';
import 'package:stalkwise/features/transactions/transaction_data.dart';

class SavingsDashboardScreen extends StatelessWidget {
  const SavingsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: SavingsStore.instance,
          builder: (context, child) {
            final store = SavingsStore.instance;
            final featuredGoal = store.featuredGoal;
            final goals = store.goals;
            final gamification = InsightsEngine.gamification(
              currentStreak: featuredGoal == null ? 0 : store.currentStreak(featuredGoal),
              bestStreak: featuredGoal == null
                  ? store.bestStreakAcrossGoals()
                  : store.bestStreak(featuredGoal),
              totalSaved: store.totalSavedAcrossGoals(),
              activeGoals: goals.length,
            );
            final featuredProjection = featuredGoal == null
                ? null
                : InsightsEngine.projection(
                    currentSaved: store.totalSaved(featuredGoal),
                    monthlySavingsRate:
                        InsightsEngine.contributionToMonthlyAmount(featuredGoal),
                    goalAmount: featuredGoal.targetAmount,
                    months: 12,
                  );

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Savings',
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Build momentum with streaks, levels, and focused goals.',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          FilledButton.tonal(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const CreateGoalScreen(),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.primary.withOpacity(0.14),
                              foregroundColor: AppTheme.textPrimary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: const Text('Create Goal'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final compact = constraints.maxWidth < 430;
                          if (compact) {
                            return Column(
                              children: [
                                _SummaryCard(
                                  label: 'Total saved',
                                  value: formatCurrency(store.totalSavedAcrossGoals()),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _SummaryCard(
                                        label: 'Active goals',
                                        value: '${goals.length}',
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _SummaryCard(
                                        label: 'Best streak',
                                        value: '${store.bestStreakAcrossGoals()}',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Expanded(
                                child: _SummaryCard(
                                  label: 'Total saved',
                                  value: formatCurrency(store.totalSavedAcrossGoals()),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SummaryCard(
                                  label: 'Active goals',
                                  value: '${goals.length}',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SummaryCard(
                                  label: 'Best streak',
                                  value: '${store.bestStreakAcrossGoals()}',
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      if (featuredGoal != null)
                        _FeaturedGoalCard(goal: featuredGoal)
                      else
                        _EmptyState(
                          onCreate: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const CreateGoalScreen(),
                              ),
                            );
                          },
                        ),
                      if (featuredGoal != null) ...[
                        const SizedBox(height: 18),
                        StreakWidget(
                          streak: store.currentStreak(featuredGoal),
                          bestStreak: store.bestStreak(featuredGoal),
                          levelProgress: gamification.levelProgress,
                          badges: gamification.badges,
                          nextMilestone: gamification.nextMilestone,
                        ),
                        const SizedBox(height: 18),
                        if (featuredProjection != null)
                          ProjectionChart(
                            snapshot: featuredProjection,
                            goalLabel: featuredGoal.title,
                          ),
                      ],
                      if (goals.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text(
                          'Categories',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: goals
                              .map((goal) => goal.category)
                              .toSet()
                              .map((category) => _CategoryChip(label: category))
                              .toList(),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'All goals',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...goals.map(
                          (goal) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _GoalListCard(goal: goal),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedGoalCard extends StatelessWidget {
  const _FeaturedGoalCard({
    required this.goal,
  });

  final SavingsGoal goal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = SavingsStore.instance;
    final progress = store.progress(goal);
    final saved = store.totalSaved(goal);
    final remaining = store.remainingAmount(goal);
    final currentStreak = store.currentStreak(goal);
    final bestStreak = store.bestStreak(goal);

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: AppTheme.heroGradient(),
        border: Border.all(color: AppTheme.highlightBorder),
        boxShadow: AppTheme.depthShadow(highlighted: true),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Habit Engine',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _Badge(label: store.frequencyLabel(goal.frequency)),
              const SizedBox(width: 8),
              _Badge(label: store.levelLabel(goal)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            goal.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            goal.motivation.isEmpty
                ? 'Stay consistent and let small deposits build real progress.'
                : goal.motivation,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.white.withOpacity(0.08),
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${(progress * 100).round()}% complete',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MiniMetric(
                  label: 'Saved',
                  value: formatCurrency(saved),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniMetric(
                  label: 'Remaining',
                  value: formatCurrency(remaining),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MiniMetric(
                  label: 'Contribution',
                  value: formatCurrency(goal.contributionAmount),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniMetric(
                  label: 'Time remaining',
                  value: store.timeEstimate(goal),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MiniMetric(
                  label: 'Current streak',
                  value: '\u{1F525} $currentStreak',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniMetric(
                  label: 'Best streak',
                  value: '\u{1F3C6} $bestStreak',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => showAddSavingsSheet(context, goal),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textPrimary,
                    side: BorderSide(color: Colors.white.withOpacity(0.10)),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text('Add Savings'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => GoalDetailScreen(goalId: goal.id),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text('View Goal'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoalListCard extends StatelessWidget {
  const _GoalListCard({
    required this.goal,
  });

  final SavingsGoal goal;

  @override
  Widget build(BuildContext context) {
    final store = SavingsStore.instance;
    final saved = store.totalSaved(goal);
    final streak = store.currentStreak(goal);
    return GoalCard(
      title: goal.title,
      saved: saved,
      target: goal.targetAmount,
      timeRemaining: store.timeEstimate(goal),
      trailing: _Badge(
        label: '${store.frequencyLabel(goal.frequency)} • $streak',
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => GoalDetailScreen(goalId: goal.id),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.onCreate,
  });

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.24),
            blurRadius: 24,
            spreadRadius: -14,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primary.withOpacity(0.14),
              border: Border.all(color: AppTheme.primary.withOpacity(0.18)),
            ),
            child: const Icon(
              Icons.savings_rounded,
              color: Color(0xFF8EE9BC),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Create your first savings habit',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Set a goal, choose a cadence, and start building streaks with small recurring contributions.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onCreate,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Text('Create Goal'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(999),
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

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(999),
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

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
