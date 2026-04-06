import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:stalkwise/core/app_ui.dart';
import 'package:stalkwise/core/app_theme.dart';
import 'package:stalkwise/features/insights/insights_engine.dart';
import 'package:stalkwise/features/transactions/transaction_data.dart';

class InsightCard extends StatelessWidget {
  const InsightCard({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsets.all(AppTheme.space20),
    this.onTap,
    this.highlighted = false,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppSurface(
      padding: padding,
      onTap: onTap,
      highlighted: highlighted,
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
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w800,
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
                const SizedBox(width: 12),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class LevelProgressBar extends StatelessWidget {
  const LevelProgressBar({
    super.key,
    required this.progress,
    this.height = 8,
  });

  final double progress;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: height,
        color: Colors.white.withOpacity(0.07),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFF74E7B0),
                      AppTheme.primary,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accentGlow.withOpacity(0.18),
                      blurRadius: 14,
                      spreadRadius: -6,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class StreakWidget extends StatelessWidget {
  const StreakWidget({
    super.key,
    required this.streak,
    this.bestStreak,
    this.levelProgress,
    this.badges = const [],
    this.nextMilestone,
  });

  final int streak;
  final int? bestStreak;
  final LevelProgress? levelProgress;
  final List<String> badges;
  final int? nextMilestone;

  @override
  Widget build(BuildContext context) {
    final milestone = streak >= 30
        ? '30 day milestone'
        : streak >= 10
            ? '10 day milestone'
            : streak >= 5
                ? '5 day streak unlocked'
                : 'Start your streak';
    return InsightCard(
      title: 'Savings streak',
      subtitle: 'Consistency compounds faster than intensity',
      highlighted: streak > 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFF925C).withOpacity(0.16),
                  border: Border.all(
                    color: const Color(0xFFFF925C).withOpacity(0.20),
                  ),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: Color(0xFFFF925C),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$streak day streak',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      milestone,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (levelProgress != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Level ${levelProgress!.currentLevel}',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                Text(
                  '${levelProgress!.currentXp}/${levelProgress!.xpThreshold} XP',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            LevelProgressBar(progress: levelProgress!.progress),
          ],
          if (bestStreak != null || nextMilestone != null) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (bestStreak != null)
                  _BadgePill(label: 'Best $bestStreak days'),
                if (nextMilestone != null)
                  _BadgePill(label: 'Next reward at $nextMilestone'),
              ],
            ),
          ],
          if (badges.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: badges.map((badge) => _BadgePill(label: badge)).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class ProjectionChart extends StatelessWidget {
  const ProjectionChart({
    super.key,
    required this.snapshot,
    this.goalLabel,
  });

  final ProjectionSnapshot snapshot;
  final String? goalLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxValue = snapshot.points.fold<double>(
      0,
      (current, item) => math.max(current, math.max(item.projectedAmount, item.goalAmount)),
    );
    final upperBound = maxValue <= 0 ? 1.0 : maxValue * 1.12;

    return InsightCard(
      title: 'Projected runway',
      subtitle: snapshot.monthsToGoal == null
          ? 'The current pace needs a stronger savings rate'
          : goalLabel == null
              ? 'At current pace, you will reach your goal in ${snapshot.monthsToGoal} months'
              : 'At current pace, you will reach $goalLabel in ${snapshot.monthsToGoal} months',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: AppTheme.primary.withOpacity(0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppTheme.primary.withOpacity(0.18)),
        ),
        child: Text(
          '${formatCurrency(snapshot.monthlyRate)}/mo',
          style: theme.textTheme.labelMedium?.copyWith(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      child: SizedBox(
        height: 210,
        child: LineChart(
          _buildChartData(
            context: context,
            theme: theme,
            upperBound: upperBound,
          ),
        ),
      ),
    );
  }

  LineChartData _buildChartData({
    required BuildContext context,
    required ThemeData theme,
    required double upperBound,
  }) {
    final projectedSpots = List.generate(snapshot.points.length, (index) {
      return FlSpot(index.toDouble(), snapshot.points[index].projectedAmount);
    });
    final goalSpots = List.generate(snapshot.points.length, (index) {
      return FlSpot(index.toDouble(), snapshot.points[index].goalAmount);
    });

    return LineChartData(
      minX: 0,
      maxX: (snapshot.points.length - 1).toDouble(),
      minY: 0,
      maxY: upperBound,
      clipData: FlClipData.all(),
      borderData: FlBorderData(show: false),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: upperBound / 4,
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
                  index >= snapshot.points.length ||
                  (value - index).abs() > 0.001) {
                return const SizedBox.shrink();
              }
              return SideTitleWidget(
                axisSide: meta.axisSide,
                space: 10,
                child: Text(
                  snapshot.points[index].label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w700,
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
        touchTooltipData: LineTouchTooltipData(
          tooltipBgColor: AppTheme.card.withOpacity(0.96),
          tooltipRoundedRadius: 14,
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              final index = spot.x.round();
              final point = snapshot.points[index];
              final isGoalLine = spot.barIndex == 0;
              return LineTooltipItem(
                isGoalLine
                    ? 'Goal ${formatCurrency(point.goalAmount)}'
                    : '${point.label}\n${formatCurrency(point.projectedAmount)}',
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
          spots: goalSpots,
          isCurved: false,
          color: Colors.white.withOpacity(0.26),
          barWidth: 2,
          dashArray: const [6, 6],
          dotData: FlDotData(show: false),
          belowBarData: BarAreaData(show: false),
        ),
        LineChartBarData(
          spots: projectedSpots,
          isCurved: true,
          curveSmoothness: 0.28,
          preventCurveOverShooting: true,
          gradient: LinearGradient(
            colors: [
              AppTheme.primary,
              AppTheme.primaryBright,
              const Color(0xFF8EE9BC),
            ],
          ),
          barWidth: 4,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            checkToShowDot: (spot, barData) =>
                spot.x.round() == snapshot.points.length - 1,
            getDotPainter: (spot, percent, bar, index) {
              final reached = snapshot.points[index].projectedAmount >=
                  snapshot.points[index].goalAmount;
              return FlDotCirclePainter(
                radius: 4.5,
                color: reached ? const Color(0xFFCBF8DF) : AppTheme.primaryBright,
                strokeWidth: 2.5,
                strokeColor: AppTheme.card,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.primary.withOpacity(0.22),
                AppTheme.primary.withOpacity(0.03),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class HeatmapWidget extends StatelessWidget {
  const HeatmapWidget({
    super.key,
    required this.entries,
    this.title = 'Category heatmap',
    this.subtitle = 'High spend categories surface first',
  });

  final List<CategoryHeatmapEntry> entries;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return InsightCard(
      title: title,
      subtitle: subtitle,
      child: entries.isEmpty
          ? Text(
              'No category activity yet.',
              style: Theme.of(context).textTheme.bodySmall,
            )
          : Wrap(
              spacing: 10,
              runSpacing: 10,
              children: entries.map((entry) {
                final intensity =
                    (entry.intensity.clamp(0.0, 1.0) as num).toDouble();
                final color = Color.lerp(
                  AppTheme.primary.withOpacity(0.22),
                  AppTheme.expense.withOpacity(0.72),
                  intensity,
                )!;
                return Container(
                  width: 140,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.06)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.label,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        formatCurrency(entry.amount),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }
}

class GoalCard extends StatelessWidget {
  const GoalCard({
    super.key,
    required this.title,
    required this.saved,
    required this.target,
    required this.timeRemaining,
    this.trailing,
    this.onTap,
  });

  final String title;
  final double saved;
  final double target;
  final String timeRemaining;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final progress = target <= 0 ? 0.0 : (saved / target).clamp(0.0, 1.0);
    return InsightCard(
      title: title,
      subtitle: '${formatCurrency(saved)} saved of ${formatCurrency(target)}',
      trailing: trailing,
      onTap: onTap,
      highlighted: progress >= 0.65,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LevelProgressBar(progress: progress),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${(progress * 100).round()}% complete',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Text(
                timeRemaining,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
