import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:stalkwise/features/savings/savings_models.dart';
import 'package:stalkwise/features/transactions/transaction_data.dart';

class SafeToSaveSnapshot {
  const SafeToSaveSnapshot({
    required this.balance,
    required this.income,
    required this.expenses,
    required this.averageDailySpend,
    required this.remainingDays,
    required this.estimatedUpcomingExpenses,
    required this.safeToSave,
  });

  final double balance;
  final double income;
  final double expenses;
  final double averageDailySpend;
  final int remainingDays;
  final double estimatedUpcomingExpenses;
  final double safeToSave;
}

class RecurringPaymentInsight {
  const RecurringPaymentInsight({
    required this.title,
    required this.count,
    required this.averageAmount,
  });

  final String title;
  final int count;
  final double averageAmount;
}

class SpendingFlowSnapshot {
  const SpendingFlowSnapshot({
    required this.income,
    required this.savings,
    required this.categories,
    required this.recurringLeaks,
  });

  final double income;
  final double savings;
  final List<SpendingFlowSegment> categories;
  final List<RecurringPaymentInsight> recurringLeaks;
}

class SpendingFlowSegment {
  const SpendingFlowSegment({
    required this.label,
    required this.amount,
    required this.share,
    required this.highlight,
  });

  final String label;
  final double amount;
  final double share;
  final bool highlight;
}

class ProjectionPoint {
  const ProjectionPoint({
    required this.label,
    required this.projectedAmount,
    required this.goalAmount,
  });

  final String label;
  final double projectedAmount;
  final double goalAmount;
}

class ProjectionSnapshot {
  const ProjectionSnapshot({
    required this.monthlyRate,
    required this.monthsToGoal,
    required this.points,
  });

  final double monthlyRate;
  final int? monthsToGoal;
  final List<ProjectionPoint> points;
}

class CategoryHeatmapEntry {
  const CategoryHeatmapEntry({
    required this.label,
    required this.amount,
    required this.intensity,
  });

  final String label;
  final double amount;
  final double intensity;
}

class RoundUpSimulationSnapshot {
  const RoundUpSimulationSnapshot({
    required this.totalRoundUp,
    required this.eligibleTransactions,
    required this.projectedAnnualSavings,
  });

  final double totalRoundUp;
  final int eligibleTransactions;
  final double projectedAnnualSavings;
}

class SubscriptionRadarItem {
  const SubscriptionRadarItem({
    required this.title,
    required this.averageAmount,
    required this.charges,
    required this.flaggedUnused,
  });

  final String title;
  final double averageAmount;
  final int charges;
  final bool flaggedUnused;
}

class SubscriptionRadarSnapshot {
  const SubscriptionRadarSnapshot({
    required this.items,
    required this.monthlyCommitment,
    required this.flaggedUnusedCount,
  });

  final List<SubscriptionRadarItem> items;
  final double monthlyCommitment;
  final int flaggedUnusedCount;

  int get count => items.length;
}

class SpendingMoodSnapshot {
  const SpendingMoodSnapshot({
    required this.happyAmount,
    required this.neutralAmount,
    required this.regretAmount,
  });

  final double happyAmount;
  final double neutralAmount;
  final double regretAmount;

  double get total => happyAmount + neutralAmount + regretAmount;

  double get happyPercent => total == 0 ? 0 : (happyAmount / total) * 100;
  double get neutralPercent => total == 0 ? 0 : (neutralAmount / total) * 100;
  double get regretPercent => total == 0 ? 0 : (regretAmount / total) * 100;
}

class PeerComparisonInsight {
  const PeerComparisonInsight({
    required this.category,
    required this.userAmount,
    required this.benchmarkAmount,
    required this.deltaPercent,
  });

  final String category;
  final double userAmount;
  final double benchmarkAmount;
  final int deltaPercent;
}

class PriceDropAlert {
  const PriceDropAlert({
    required this.title,
    required this.savingsAmount,
  });

  final String title;
  final double savingsAmount;
}

class WeeklySpendingComparisonSnapshot {
  const WeeklySpendingComparisonSnapshot({
    required this.thisWeekTotal,
    required this.lastWeekTotal,
    required this.deltaPercent,
  });

  final double thisWeekTotal;
  final double lastWeekTotal;
  final int deltaPercent;

  bool get hasData => thisWeekTotal > 0 || lastWeekTotal > 0;
  bool get isWorse => deltaPercent > 0;
  bool get isImprovement => deltaPercent <= 0;
  int get absolutePercent => deltaPercent.abs();
}

enum SmartInsightTone { positive, neutral, warning }

class SmartInsightItem {
  const SmartInsightItem({
    required this.title,
    required this.body,
    required this.icon,
    required this.tone,
  });

  final String title;
  final String body;
  final IconData icon;
  final SmartInsightTone tone;
}

class LevelProgress {
  const LevelProgress({
    required this.currentLevel,
    required this.currentXp,
    required this.xpThreshold,
    required this.progress,
  });

  final int currentLevel;
  final int currentXp;
  final int xpThreshold;
  final double progress;
}

class GamificationSnapshot {
  const GamificationSnapshot({
    required this.currentStreak,
    required this.bestStreak,
    required this.levelProgress,
    required this.badges,
    required this.nextMilestone,
  });

  final int currentStreak;
  final int bestStreak;
  final LevelProgress levelProgress;
  final List<String> badges;
  final int nextMilestone;
}

class InsightsEngine {
  static SafeToSaveSnapshot safeToSave({
    required List<TransactionItem> periodItems,
    required List<TransactionItem> allItems,
    required double balance,
    DateTime? now,
  }) {
    final resolvedNow = now ?? DateTime.now();
    final income = periodItems
        .where((item) => item.income)
        .fold<double>(0, (sum, item) => sum + item.amountValue);
    final expenses = periodItems
        .where((item) => !item.income)
        .fold<double>(0, (sum, item) => sum + item.amountValue);
    final remainingDays = _remainingDaysInMonth(resolvedNow);
    final averageDailySpend = _averageDailySpend(
      items: allItems,
      now: resolvedNow,
      remainingDays: remainingDays,
    );
    final estimatedUpcomingExpenses = averageDailySpend * remainingDays;

    return SafeToSaveSnapshot(
      balance: balance,
      income: income,
      expenses: expenses,
      averageDailySpend: averageDailySpend,
      remainingDays: remainingDays,
      estimatedUpcomingExpenses: estimatedUpcomingExpenses,
      safeToSave: math.max(balance - estimatedUpcomingExpenses, 0.0),
    );
  }

  static List<RecurringPaymentInsight> recurringPayments(
    List<TransactionItem> items,
  ) {
    final grouped = <String, List<TransactionItem>>{};

    for (final item in items.where(
      (entry) => !entry.income && !entry.dateTime.isAfter(DateTime.now()),
    )) {
      final key = '${item.category}|${_normalizeTransactionTitle(item.title)}';
      grouped.putIfAbsent(key, () => []).add(item);
    }

    return grouped.values
        .where((entries) => entries.length >= 2)
        .map((entries) {
          final average = entries.fold<double>(
                0,
                (sum, item) => sum + item.amountValue,
              ) /
              entries.length;
          return RecurringPaymentInsight(
            title: entries.first.title,
            count: entries.length,
            averageAmount: average,
          );
        })
        .toList()
      ..sort((a, b) {
        final countCompare = b.count.compareTo(a.count);
        if (countCompare != 0) return countCompare;
        return b.averageAmount.compareTo(a.averageAmount);
      });
  }

  static SpendingFlowSnapshot spendingFlow(List<TransactionItem> items) {
    final income = items
        .where((item) => item.income)
        .fold<double>(0, (sum, item) => sum + item.amountValue);
    final expenseTotals = <String, double>{};

    for (final item in items.where((entry) => !entry.income)) {
      expenseTotals[item.category] = (expenseTotals[item.category] ?? 0) + item.amountValue;
    }

    final sortedCategories = expenseTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final totalExpense = sortedCategories.fold<double>(0, (sum, item) => sum + item.value);
    final leakCategories = {'Food', 'Bills', 'Travel', 'Shopping'};

    return SpendingFlowSnapshot(
      income: income,
      savings: math.max(income - totalExpense, 0.0),
      recurringLeaks: recurringPayments(items).take(3).toList(),
      categories: sortedCategories.take(4).map((entry) {
        final share = totalExpense == 0 ? 0.0 : entry.value / totalExpense;
        return SpendingFlowSegment(
          label: entry.key,
          amount: entry.value,
          share: share,
          highlight: leakCategories.contains(entry.key),
        );
      }).toList(),
    );
  }

  static double monthlySavingsRateFromTransactions(
    List<TransactionItem> items,
    DateTimeRange range,
  ) {
    final summary = TransactionSummary(
      income: items
          .where((item) => item.income)
          .fold<double>(0, (sum, item) => sum + item.amountValue),
      expenses: items
          .where((item) => !item.income)
          .fold<double>(0, (sum, item) => sum + item.amountValue),
    );
    final net = summary.balance;
    if (net <= 0) return 0;

    final days = math.max(range.duration.inDays.abs(), 1);
    final monthlyMultiplier = 30 / days;
    return net * monthlyMultiplier;
  }

  static ProjectionSnapshot projection({
    required double currentSaved,
    required double monthlySavingsRate,
    required double goalAmount,
    int months = 12,
  }) {
    final labels = ['Now', 'M1', 'M2', 'M3', 'M4', 'M5', 'M6', 'M7', 'M8', 'M9', 'M10', 'M11', 'M12'];
    final clampedMonths = months.clamp(6, 12);
    final points = <ProjectionPoint>[
      ProjectionPoint(
        label: labels.first,
        projectedAmount: currentSaved,
        goalAmount: goalAmount,
      ),
    ];

    for (var month = 1; month <= clampedMonths; month++) {
      points.add(
        ProjectionPoint(
          label: labels[month],
          projectedAmount: currentSaved + (monthlySavingsRate * month),
          goalAmount: goalAmount,
        ),
      );
    }

    final monthsToGoal = monthlySavingsRate <= 0 || currentSaved >= goalAmount
        ? (currentSaved >= goalAmount ? 0 : null)
        : ((goalAmount - currentSaved) / monthlySavingsRate).ceil();

    return ProjectionSnapshot(
      monthlyRate: monthlySavingsRate,
      monthsToGoal: monthsToGoal,
      points: points,
    );
  }

  static List<CategoryHeatmapEntry> categoryHeatmap(
    List<TransactionItem> items,
  ) {
    final categoryTotals = <String, double>{};
    for (final item in items.where((entry) => !entry.income)) {
      categoryTotals[item.category] =
          (categoryTotals[item.category] ?? 0) + item.amountValue;
    }

    if (categoryTotals.isEmpty) {
      return const [];
    }

    final entries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final peak = entries.first.value;

    return entries.map((entry) {
      return CategoryHeatmapEntry(
        label: entry.key,
        amount: entry.value,
        intensity: peak == 0 ? 0 : entry.value / peak,
      );
    }).toList();
  }

  static RoundUpSimulationSnapshot roundUpSimulation(
    List<TransactionItem> items,
  ) {
    final expenses = items.where((item) => !item.income).toList();
    final totalRoundUp = expenses.fold<double>(0, (sum, item) {
      final rounded = item.amountValue.ceilToDouble();
      return sum + (rounded - item.amountValue);
    });

    return RoundUpSimulationSnapshot(
      totalRoundUp: totalRoundUp,
      eligibleTransactions: expenses.length,
      projectedAnnualSavings: totalRoundUp * 12,
    );
  }

  static SubscriptionRadarSnapshot subscriptionRadar(
    List<TransactionItem> items,
  ) {
    final recurring = recurringPayments(items);
    final entries = recurring.take(4).map((item) {
      final normalized = item.title.toLowerCase();
      final flaggedUnused = normalized.contains('stream') ||
          normalized.contains('music') ||
          normalized.contains('video') ||
          item.averageAmount < 20;
      return SubscriptionRadarItem(
        title: item.title,
        averageAmount: item.averageAmount,
        charges: item.count,
        flaggedUnused: flaggedUnused,
      );
    }).toList();

    return SubscriptionRadarSnapshot(
      items: entries,
      monthlyCommitment: entries.fold<double>(
        0,
        (sum, item) => sum + item.averageAmount,
      ),
      flaggedUnusedCount: entries.where((item) => item.flaggedUnused).length,
    );
  }

  static SpendingMoodSnapshot spendingMood(List<TransactionItem> items) {
    var happyAmount = 0.0;
    var neutralAmount = 0.0;
    var regretAmount = 0.0;

    for (final item in items.where((entry) => !entry.income)) {
      switch (item.sentiment) {
        case SpendingSentiment.happy:
          happyAmount += item.amountValue;
          break;
        case SpendingSentiment.neutral:
          neutralAmount += item.amountValue;
          break;
        case SpendingSentiment.regret:
          regretAmount += item.amountValue;
          break;
      }
    }

    return SpendingMoodSnapshot(
      happyAmount: happyAmount,
      neutralAmount: neutralAmount,
      regretAmount: regretAmount,
    );
  }

  static PeerComparisonInsight? peerComparison(List<TransactionItem> items) {
    final expenseTotals = <String, double>{};
    for (final item in items.where((entry) => !entry.income)) {
      expenseTotals[item.category] =
          (expenseTotals[item.category] ?? 0) + item.amountValue;
    }

    if (expenseTotals.isEmpty) {
      return null;
    }

    const benchmarkShare = <String, double>{
      'Food': 0.22,
      'Travel': 0.10,
      'Shopping': 0.12,
      'Bills': 0.28,
      'Others': 0.08,
    };

    final totalExpense =
        expenseTotals.values.fold<double>(0, (sum, value) => sum + value);
    PeerComparisonInsight? bestInsight;

    for (final entry in expenseTotals.entries) {
      final benchmark = (benchmarkShare[entry.key] ?? 0.14) * totalExpense;
      final deltaPercent = benchmark == 0
          ? 0
          : (((entry.value - benchmark) / benchmark) * 100).round();
      final candidate = PeerComparisonInsight(
        category: entry.key,
        userAmount: entry.value,
        benchmarkAmount: benchmark,
        deltaPercent: deltaPercent,
      );

      if (bestInsight == null ||
          candidate.deltaPercent > bestInsight.deltaPercent) {
        bestInsight = candidate;
      }
    }

    return bestInsight;
  }

  static List<PriceDropAlert> priceDropAlerts(List<TransactionItem> items) {
    final candidates = items
        .where(
          (item) =>
              !item.income &&
              (item.category == 'Shopping' || item.category == 'Travel') &&
              item.amountValue >= 20,
        )
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    return candidates.take(2).map((item) {
      final simulatedDrop =
          item.category == 'Travel' ? item.amountValue * 0.12 : item.amountValue * 0.08;
      return PriceDropAlert(
        title: item.title,
        savingsAmount: simulatedDrop,
      );
    }).toList();
  }

  static WeeklySpendingComparisonSnapshot weeklySpendingComparison({
    required List<TransactionItem> thisWeekItems,
    required List<TransactionItem> lastWeekItems,
  }) {
    final thisWeekTotal = thisWeekItems
        .where((item) => !item.income)
        .fold<double>(0, (sum, item) => sum + item.amountValue);
    final lastWeekTotal = lastWeekItems
        .where((item) => !item.income)
        .fold<double>(0, (sum, item) => sum + item.amountValue);

    final deltaPercent = switch ((thisWeekTotal, lastWeekTotal)) {
      (0, 0) => 0,
      (_, 0) => 100,
      _ => (((thisWeekTotal - lastWeekTotal) / lastWeekTotal) * 100).round(),
    };

    return WeeklySpendingComparisonSnapshot(
      thisWeekTotal: thisWeekTotal,
      lastWeekTotal: lastWeekTotal,
      deltaPercent: deltaPercent,
    );
  }

  static List<SmartInsightItem> smartInsights({
    required List<TransactionItem> currentItems,
    required List<TransactionItem> previousItems,
    required String periodLabel,
  }) {
    final currentSpend = currentItems
        .where((item) => !item.income)
        .fold<double>(0, (sum, item) => sum + item.amountValue);
    final currentIncome = currentItems
        .where((item) => item.income)
        .fold<double>(0, (sum, item) => sum + item.amountValue);
    final previousSpend = previousItems
        .where((item) => !item.income)
        .fold<double>(0, (sum, item) => sum + item.amountValue);
    final recurring = recurringPayments(currentItems);
    final subscriptions = subscriptionRadar(currentItems);
    final mood = spendingMood(currentItems);
    final peer = peerComparison(currentItems);
    final alerts = priceDropAlerts(currentItems);
    final safe = safeToSave(
      periodItems: currentItems,
      allItems: currentItems,
      balance: currentIncome - currentSpend,
    );

    final categoryTotals = <String, double>{};
    for (final item in currentItems.where((entry) => !entry.income)) {
      categoryTotals[item.category] = (categoryTotals[item.category] ?? 0) + item.amountValue;
    }
    final topCategory = categoryTotals.entries.isEmpty
        ? null
        : (categoryTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first;

    final spendingChangePercent = previousSpend == 0
        ? 0
        : (((currentSpend - previousSpend) / previousSpend) * 100).round();

    final insights = <SmartInsightItem>[
      SmartInsightItem(
        title: spendingChangePercent > 0
            ? 'Spending increased $spendingChangePercent% this $periodLabel'
            : 'Spending stayed controlled this $periodLabel',
        body: spendingChangePercent > 0
            ? 'Your outflow rose to ${formatCurrency(currentSpend)}, so watch the categories pushing the change.'
            : 'Your outflow is ${formatCurrency(currentSpend)}, holding steadier than the prior period.',
        icon: Icons.trending_up_rounded,
        tone: spendingChangePercent > 0 ? SmartInsightTone.warning : SmartInsightTone.positive,
      ),
      SmartInsightItem(
        title: topCategory == null
            ? 'No spending category leads yet'
            : 'Highest spend category: ${topCategory.key}',
        body: topCategory == null
            ? 'Add more transaction history to unlock category-level recommendations.'
            : '${formatCurrency(topCategory.value)} is concentrated in ${topCategory.key.toLowerCase()}, making it your clearest leak to optimize.',
        icon: Icons.pie_chart_outline_rounded,
        tone: SmartInsightTone.neutral,
      ),
      SmartInsightItem(
        title: 'You can safely save ${formatCurrency(safe.safeToSave)} today',
        body: recurring.isEmpty
            ? 'No repeated payments are pulling cash away right now, so more of your balance is available to save.'
            : 'After reserving for about ${formatCurrency(safe.estimatedUpcomingExpenses)} in upcoming recurring costs, this is your safer saving amount.',
        icon: Icons.savings_rounded,
        tone: SmartInsightTone.positive,
      ),
    ];

    if (subscriptions.count > 0) {
      insights.add(
        SmartInsightItem(
          title: 'You have ${subscriptions.count} repeated subscriptions',
          body: subscriptions.flaggedUnusedCount > 0
              ? '${subscriptions.flaggedUnusedCount} of them look low-usage in this demo radar, so review those first.'
              : 'Your recurring services are costing about ${formatCurrency(subscriptions.monthlyCommitment)} each cycle.',
          icon: Icons.subscriptions_rounded,
          tone: subscriptions.flaggedUnusedCount > 0
              ? SmartInsightTone.warning
              : SmartInsightTone.neutral,
        ),
      );
    }

    if (mood.total > 0) {
      insights.add(
        SmartInsightItem(
          title:
              '${mood.regretPercent.round()}% of spend is landing in regret purchases',
          body: mood.regretAmount > 0
              ? '${formatCurrency(mood.regretAmount)} is tagged as low-value spending, which is the easiest money to redirect into savings.'
              : 'Most of your spending is neutral or happy, which is a healthy signal for long-term habit building.',
          icon: Icons.sentiment_satisfied_alt_rounded,
          tone: mood.regretAmount > 0
              ? SmartInsightTone.warning
              : SmartInsightTone.positive,
        ),
      );
    }

    if (peer != null) {
      final delta = peer.deltaPercent.abs();
      final direction = peer.deltaPercent >= 0 ? 'more' : 'less';
      insights.add(
        SmartInsightItem(
          title:
              'You spend $delta% $direction on ${peer.category.toLowerCase()} than similar users',
          body:
              'Your ${peer.category.toLowerCase()} spend is ${formatCurrency(peer.userAmount)} versus a simulated benchmark of ${formatCurrency(peer.benchmarkAmount)}.',
          icon: Icons.people_alt_rounded,
          tone:
              peer.deltaPercent > 0 ? SmartInsightTone.warning : SmartInsightTone.positive,
        ),
      );
    }

    if (alerts.isNotEmpty) {
      final topAlert = alerts.first;
      insights.add(
        SmartInsightItem(
          title: '${topAlert.title} looks cheaper now',
          body:
              'Mock refund radar suggests a possible ${formatCurrency(topAlert.savingsAmount)} price drop opportunity on that recent purchase.',
          icon: Icons.local_offer_outlined,
          tone: SmartInsightTone.neutral,
        ),
      );
    }

    return insights;
  }

  static List<String> achievementBadges({
    required int streak,
    required int level,
    required int activeGoals,
  }) {
    final badges = <String>[];
    if (streak >= 5) badges.add('5 day streak');
    if (streak >= 10) badges.add('10 day saver');
    if (level >= 3) badges.add('Level $level Saver');
    if (activeGoals >= 3) badges.add('Multi-goal planner');
    if (badges.isEmpty) badges.add('Getting started');
    return badges.take(3).toList();
  }

  static int getNextLevelThreshold(int level) {
    final safeLevel = level < 1 ? 1 : level;
    return 1000 * (safeLevel + 1);
  }

  static LevelProgress resolveLevelProgress(int totalXp) {
    var currentLevel = 1;
    var currentXp = totalXp < 0 ? 0 : totalXp;
    var xpThreshold = getNextLevelThreshold(currentLevel);

    while (currentXp >= xpThreshold) {
      currentXp -= xpThreshold;
      currentLevel += 1;
      xpThreshold = getNextLevelThreshold(currentLevel);
    }

    return LevelProgress(
      currentLevel: currentLevel,
      currentXp: currentXp,
      xpThreshold: xpThreshold,
      progress: xpThreshold == 0 ? 0 : currentXp / xpThreshold,
    );
  }

  static int profileXp({
    required double totalSaved,
    required int streak,
    required int activeGoals,
  }) {
    return ((totalSaved / 10) + (streak * 120) + (activeGoals * 180)).round();
  }

  static double contributionToMonthlyAmount(SavingsGoal goal) {
    return switch (goal.frequency) {
      SavingsFrequency.daily => goal.contributionAmount * 30,
      SavingsFrequency.weekly => goal.contributionAmount * 4.3,
      SavingsFrequency.monthly => goal.contributionAmount,
    };
  }

  static GamificationSnapshot gamification({
    required int currentStreak,
    required int bestStreak,
    required double totalSaved,
    required int activeGoals,
  }) {
    final xp = profileXp(
      totalSaved: totalSaved,
      streak: bestStreak,
      activeGoals: activeGoals,
    );
    final levelProgress = resolveLevelProgress(xp);
    final badges = achievementBadges(
      streak: bestStreak,
      level: levelProgress.currentLevel,
      activeGoals: activeGoals,
    );

    int nextMilestone;
    if (currentStreak < 5) {
      nextMilestone = 5;
    } else if (currentStreak < 10) {
      nextMilestone = 10;
    } else if (currentStreak < 30) {
      nextMilestone = 30;
    } else {
      nextMilestone = currentStreak + 10;
    }

    return GamificationSnapshot(
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      levelProgress: levelProgress,
      badges: badges,
      nextMilestone: nextMilestone,
    );
  }

  static String _normalizeTransactionTitle(String value) {
    final lower = value.trim().toLowerCase();
    final withoutDigits = lower.replaceAll(RegExp(r'\d+'), '');
    return withoutDigits.replaceAll(RegExp(r'[^a-z ]'), '').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static double _averageDailySpend({
    required List<TransactionItem> items,
    required DateTime now,
    required int remainingDays,
  }) {
    final expenses = items.where((item) => !item.income).toList();
    if (expenses.isEmpty) {
      return 0;
    }

    final weeklyAverage = _windowedDailyAverage(
      items: expenses,
      start: now.subtract(const Duration(days: 27)),
      end: now,
    );
    final monthlyAverage = _windowedDailyAverage(
      items: expenses,
      start: DateTime(now.year, now.month - 2, now.day),
      end: now,
    );
    final scheduledAverage = remainingDays == 0
        ? 0.0
        : _scheduledUpcomingExpenses(
              items: expenses,
              now: now,
            ) /
            remainingDays;
    final recurringAverage = _recurringDailyAverage(
      items: expenses,
      now: now,
      remainingDays: remainingDays,
    );

    return [
      weeklyAverage,
      monthlyAverage,
      scheduledAverage,
      recurringAverage,
    ].reduce(math.max);
  }

  static double _windowedDailyAverage({
    required Iterable<TransactionItem> items,
    required DateTime start,
    required DateTime end,
  }) {
    final normalizedEnd = DateTime(end.year, end.month, end.day, 23, 59);
    final filtered = items
        .where(
          (item) =>
              !item.isScheduled &&
              !item.dateTime.isBefore(start) &&
              !item.dateTime.isAfter(normalizedEnd),
        )
        .toList();
    if (filtered.isEmpty) {
      return 0;
    }

    final firstDate = filtered
        .map((item) => DateTime(item.dateTime.year, item.dateTime.month, item.dateTime.day))
        .reduce((first, second) => first.isBefore(second) ? first : second);
    final effectiveStart = firstDate.isAfter(start) ? firstDate : start;
    final days = math.max(
      normalizedEnd.difference(DateTime(
            effectiveStart.year,
            effectiveStart.month,
            effectiveStart.day,
          )).inDays +
          1,
      1,
    );
    final total = filtered.fold<double>(0, (sum, item) => sum + item.amountValue);
    return total / days;
  }

  static double _scheduledUpcomingExpenses({
    required Iterable<TransactionItem> items,
    required DateTime now,
  }) {
    final monthEnd = DateTime(now.year, now.month + 1, 0, 23, 59);
    return items
        .where(
          (item) =>
              item.isScheduled &&
              item.dateTime.isAfter(now) &&
              !item.dateTime.isAfter(monthEnd),
        )
        .fold<double>(0, (sum, item) => sum + item.amountValue);
  }

  static double _recurringDailyAverage({
    required Iterable<TransactionItem> items,
    required DateTime now,
    required int remainingDays,
  }) {
    if (remainingDays == 0) {
      return 0;
    }

    final grouped = <String, List<TransactionItem>>{};
    for (final item in items.where((item) => !item.dateTime.isAfter(now))) {
      final key = '${item.category}|${_normalizeTransactionTitle(item.title)}';
      grouped.putIfAbsent(key, () => []).add(item);
    }

    var projectedUpcoming = 0.0;
    for (final entries in grouped.values.where((entries) => entries.length >= 2)) {
      entries.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      final totalAmount = entries.fold<double>(0, (sum, item) => sum + item.amountValue);
      final averageAmount = totalAmount / entries.length;
      final intervals = <int>[];

      for (var index = 1; index < entries.length; index++) {
        final previous = entries[index - 1].dateTime;
        final current = entries[index].dateTime;
        intervals.add(current.difference(previous).inDays.abs());
      }

      final averageIntervalDays = intervals.isEmpty
          ? 30.0
          : intervals.reduce((sum, value) => sum + value) / intervals.length;
      final normalizedInterval = averageIntervalDays < 10
          ? 7.0
          : averageIntervalDays < 45
              ? 30.0
              : averageIntervalDays;
      final expectedRepeats = remainingDays / normalizedInterval;
      projectedUpcoming += averageAmount * expectedRepeats;
    }

    return projectedUpcoming / remainingDays;
  }

  static int _remainingDaysInMonth(DateTime now) {
    final monthEnd = DateTime(now.year, now.month + 1, 0);
    return math.max(monthEnd.day - now.day, 0);
  }
}
