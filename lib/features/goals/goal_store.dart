import 'package:flutter/material.dart';

class SavingsGoal {
  const SavingsGoal({
    required this.amount,
    this.description = '',
  });

  final double amount;
  final String description;
}

class GoalStore extends ChangeNotifier {
  GoalStore._();

  static final GoalStore instance = GoalStore._();

  SavingsGoal? _goal;

  SavingsGoal? get goal => _goal;

  void saveGoal({
    required double amount,
    String description = '',
  }) {
    _goal = SavingsGoal(
      amount: amount,
      description: description.trim(),
    );
    notifyListeners();
  }
}
