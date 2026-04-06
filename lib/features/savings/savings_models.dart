import 'package:flutter/material.dart';

enum SavingsFrequency { daily, weekly, monthly }

@immutable
class SavingEntry {
  const SavingEntry({
    required this.id,
    required this.amount,
    required this.createdAt,
  });

  final String id;
  final double amount;
  final DateTime createdAt;
}

@immutable
class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.contributionAmount,
    required this.motivation,
    required this.category,
    required this.frequency,
    required this.remindersEnabled,
    required this.createdAt,
    required this.entries,
  });

  final String id;
  final String title;
  final double targetAmount;
  final double contributionAmount;
  final String motivation;
  final String category;
  final SavingsFrequency frequency;
  final bool remindersEnabled;
  final DateTime createdAt;
  final List<SavingEntry> entries;

  SavingsGoal copyWith({
    String? id,
    String? title,
    double? targetAmount,
    double? contributionAmount,
    String? motivation,
    String? category,
    SavingsFrequency? frequency,
    bool? remindersEnabled,
    DateTime? createdAt,
    List<SavingEntry>? entries,
  }) {
    return SavingsGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      contributionAmount: contributionAmount ?? this.contributionAmount,
      motivation: motivation ?? this.motivation,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      createdAt: createdAt ?? this.createdAt,
      entries: entries ?? this.entries,
    );
  }
}
