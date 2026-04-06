import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:stalkwise/features/savings/savings_models.dart';

class SavingsStore extends ChangeNotifier {
  SavingsStore._();

  static final SavingsStore instance = SavingsStore._();

  final List<String> _categories = [
    'House',
    'Car',
    'Travel',
    'Emergency Fund',
  ];

  final List<SavingsGoal> _goals = [];

  UnmodifiableListView<String> get categories =>
      UnmodifiableListView(List<String>.from(_categories));

  UnmodifiableListView<SavingsGoal> get goals {
    final sorted = List<SavingsGoal>.from(_goals)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return UnmodifiableListView(sorted);
  }

  SavingsGoal? get featuredGoal {
    if (_goals.isEmpty) return null;
    final sorted = List<SavingsGoal>.from(_goals)
      ..sort((a, b) {
        final aIncomplete = progress(a) < 1;
        final bIncomplete = progress(b) < 1;
        if (aIncomplete != bIncomplete) {
          return aIncomplete ? -1 : 1;
        }
        return b.createdAt.compareTo(a.createdAt);
      });
    return sorted.first;
  }

  void addCategory(String category) {
    final normalized = category.trim();
    if (normalized.isEmpty) return;
    if (_categories.any((item) => item.toLowerCase() == normalized.toLowerCase())) {
      return;
    }
    _categories.add(normalized);
    notifyListeners();
  }

  void createGoal({
    required String title,
    required double targetAmount,
    required double contributionAmount,
    required String motivation,
    required String category,
    required SavingsFrequency frequency,
    required bool remindersEnabled,
  }) {
    addCategory(category);
    _goals.add(
      SavingsGoal(
        id: 'goal-${DateTime.now().microsecondsSinceEpoch}',
        title: title.trim(),
        targetAmount: targetAmount,
        contributionAmount: contributionAmount,
        motivation: motivation.trim(),
        category: category.trim(),
        frequency: frequency,
        remindersEnabled: remindersEnabled,
        createdAt: DateTime.now(),
        entries: const [],
      ),
    );
    notifyListeners();
  }

  void addSaving({
    required String goalId,
    required double amount,
    DateTime? date,
  }) {
    final index = _goals.indexWhere((goal) => goal.id == goalId);
    if (index == -1) return;

    final goal = _goals[index];
    final entry = SavingEntry(
      id: 'saving-${DateTime.now().microsecondsSinceEpoch}',
      amount: amount,
      createdAt: date ?? DateTime.now(),
    );

    _goals[index] = goal.copyWith(
      entries: [...goal.entries, entry]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    );
    notifyListeners();
  }

  void toggleReminder(String goalId, bool enabled) {
    final index = _goals.indexWhere((goal) => goal.id == goalId);
    if (index == -1) return;
    _goals[index] = _goals[index].copyWith(remindersEnabled: enabled);
    notifyListeners();
  }

  SavingsGoal? goalById(String id) {
    for (final goal in _goals) {
      if (goal.id == id) return goal;
    }
    return null;
  }

  double totalSaved(SavingsGoal goal) {
    return goal.entries.fold<double>(0, (sum, entry) => sum + entry.amount);
  }

  double remainingAmount(SavingsGoal goal) {
    return math.max(goal.targetAmount - totalSaved(goal), 0);
  }

  double progress(SavingsGoal goal) {
    if (goal.targetAmount <= 0) return 0;
    return math.min(totalSaved(goal) / goal.targetAmount, 1);
  }

  double suggestedPerPeriodFor({
    required double targetAmount,
    required SavingsFrequency frequency,
  }) {
    final divisor = switch (frequency) {
      SavingsFrequency.daily => 30,
      SavingsFrequency.weekly => 12,
      SavingsFrequency.monthly => 6,
    };
    return targetAmount / divisor;
  }

  double suggestedPerPeriod(SavingsGoal goal) {
    return goal.contributionAmount > 0
        ? goal.contributionAmount
        : suggestedPerPeriodFor(
            targetAmount: goal.targetAmount,
            frequency: goal.frequency,
          );
  }

  int currentStreak(SavingsGoal goal) {
    final successful = _successfulPeriods(goal);
    if (successful.isEmpty) return 0;

    final currentPeriod = _periodIndexFor(goal.frequency, DateTime.now());
    if (!successful.contains(currentPeriod)) {
      return 0;
    }

    var streak = 0;
    var probe = currentPeriod;
    while (successful.contains(probe)) {
      streak++;
      probe--;
    }
    return streak;
  }

  int bestStreak(SavingsGoal goal) {
    final successful = _successfulPeriods(goal).toList()..sort();
    if (successful.isEmpty) return 0;

    var best = 1;
    var current = 1;
    for (var index = 1; index < successful.length; index++) {
      if (successful[index] == successful[index - 1] + 1) {
        current++;
        best = math.max(best, current);
      } else {
        current = 1;
      }
    }
    return best;
  }

  int level(SavingsGoal goal) {
    final completion = progress(goal);
    final consistency = math.min(currentStreak(goal) / 8, 1);
    final score = (completion * 0.7) + (consistency * 0.3);
    if (score >= 0.72 || completion >= 0.8 || bestStreak(goal) >= 8) {
      return 3;
    }
    if (score >= 0.36 || completion >= 0.4 || bestStreak(goal) >= 4) {
      return 2;
    }
    return 1;
  }

  String levelLabel(SavingsGoal goal) => 'Level ${level(goal)}';

  String frequencyLabel(SavingsFrequency frequency) {
    return switch (frequency) {
      SavingsFrequency.daily => 'Daily',
      SavingsFrequency.weekly => 'Weekly',
      SavingsFrequency.monthly => 'Monthly',
    };
  }

  String timeEstimate(SavingsGoal goal) {
    final remaining = remainingAmount(goal);
    if (remaining <= 0) {
      return 'Goal completed';
    }

    final suggested = suggestedPerPeriod(goal);
    if (suggested <= 0) {
      return 'Set a saving cadence';
    }

    final periodsLeft = (remaining / suggested).ceil();
    final unit = switch (goal.frequency) {
      SavingsFrequency.daily => periodsLeft == 1 ? 'day' : 'days',
      SavingsFrequency.weekly => periodsLeft == 1 ? 'week' : 'weeks',
      SavingsFrequency.monthly => periodsLeft == 1 ? 'month' : 'months',
    };
    return 'About $periodsLeft $unit left';
  }

  double totalSavedAcrossGoals() {
    return _goals.fold<double>(0, (sum, goal) => sum + totalSaved(goal));
  }

  int bestStreakAcrossGoals() {
    if (_goals.isEmpty) return 0;
    return _goals.map(bestStreak).fold<int>(0, math.max);
  }

  Set<int> _successfulPeriods(SavingsGoal goal) {
    return goal.entries
        .map((entry) => _periodIndexFor(goal.frequency, entry.createdAt))
        .toSet();
  }

  int _periodIndexFor(SavingsFrequency frequency, DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return switch (frequency) {
      SavingsFrequency.daily => normalized.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay,
      SavingsFrequency.weekly =>
        _startOfWeek(normalized).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay ~/ 7,
      SavingsFrequency.monthly => normalized.year * 12 + normalized.month,
    };
  }

  DateTime _startOfWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday - DateTime.monday));
  }
}
