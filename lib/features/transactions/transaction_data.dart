import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:stalkwise/data/models/transaction_model.dart';
import 'package:stalkwise/data/services/transaction_service.dart';
import 'package:stalkwise/providers/app_settings_provider.dart';

enum TransactionType { income, expense }
enum SpendingSentiment { happy, neutral, regret }

class TransactionValidationResult {
  const TransactionValidationResult._(this.errorMessage);

  const TransactionValidationResult.success() : errorMessage = null;

  final String? errorMessage;

  bool get isValid => errorMessage == null;
}

class TransactionSummary {
  const TransactionSummary({
    required this.income,
    required this.expenses,
  });

  final double income;
  final double expenses;

  double get balance => income - expenses;

  double get savingsRatePercent {
    if (income == 0) return 0;
    return ((income - expenses) / income) * 100;
  }
}

class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.title,
    required this.category,
    required this.notes,
    required this.amountValue,
    required this.icon,
    required this.type,
    required this.dateTime,
    this.isScheduled = false,
    this.sentiment = SpendingSentiment.neutral,
  });

  final String id;
  final String title;
  final String category;
  final String notes;
  final double amountValue;
  final IconData icon;
  final TransactionType type;
  final DateTime dateTime;
  final bool isScheduled;
  final SpendingSentiment sentiment;

  bool get income => type == TransactionType.income;

  String get amount => formatTransactionAmount(amountValue, income: income);

  TransactionItem copyWith({
    String? id,
    String? title,
    String? category,
    String? notes,
    double? amountValue,
    IconData? icon,
    TransactionType? type,
    DateTime? dateTime,
    bool? isScheduled,
    SpendingSentiment? sentiment,
  }) {
    return TransactionItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      amountValue: amountValue ?? this.amountValue,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      dateTime: dateTime ?? this.dateTime,
      isScheduled: isScheduled ?? this.isScheduled,
      sentiment: sentiment ?? this.sentiment,
    );
  }
}

class TransactionStore extends ChangeNotifier {
  TransactionStore._({
    TransactionService? service,
  }) : _service = service ?? TransactionService();

  static final TransactionStore instance = TransactionStore._();

  final TransactionService _service;

  UnmodifiableListView<TransactionItem> get transactions {
    return UnmodifiableListView(
      _service.getTransactions().map(_mapModelToItem).toList(),
    );
  }

  List<TransactionItem> postedTransactions({DateTime? asOf}) {
    return _service
        .getPostedTransactions(asOf: asOf)
        .map(_mapModelToItem)
        .toList();
  }

  TransactionItem? transactionById(String id) {
    final model = _service.getTransactionById(id);
    return model == null ? null : _mapModelToItem(model);
  }

  double get availableBalance => overallSummary().balance;

  TransactionSummary overallSummary({DateTime? asOf}) {
    return _buildSummary(postedTransactions(asOf: asOf));
  }

  TransactionSummary summaryForRange(DateTimeRange range) {
    return _buildSummary(itemsInRange(range));
  }

  TransactionValidationResult addTransaction({
    required String title,
    required double amount,
    required TransactionType type,
    required String category,
    required DateTime date,
    String notes = '',
    bool isScheduled = false,
    SpendingSentiment sentiment = SpendingSentiment.neutral,
  }) {
    final validation = validateTransactionDate(
      date,
      allowFuture: isScheduled,
    );
    if (!validation.isValid) {
      return validation;
    }

    final normalizedDate = DateTime(
      date.year,
      date.month,
      date.day,
      date.hour,
      date.minute,
    );
    final scheduled = isScheduled && normalizedDate.isAfter(DateTime.now());

    _service.addTransaction(
      title: title,
      amount: amount,
      type: _typeToStorage(type),
      category: category,
      date: normalizedDate,
      notes: notes,
      isScheduled: scheduled,
      sentiment: _sentimentToStorage(sentiment),
    );
    notifyListeners();
    return const TransactionValidationResult.success();
  }

  TransactionValidationResult updateTransaction({
    required String id,
    required String title,
    required double amount,
    required TransactionType type,
    required String category,
    required DateTime date,
    String notes = '',
    bool isScheduled = false,
    SpendingSentiment sentiment = SpendingSentiment.neutral,
  }) {
    final validation = validateTransactionDate(
      date,
      allowFuture: isScheduled,
    );
    if (!validation.isValid) {
      return validation;
    }

    final existing = _service.getTransactionById(id);
    if (existing == null) {
      return const TransactionValidationResult._(
        'Transaction no longer exists',
      );
    }

    final normalizedDate = DateTime(
      date.year,
      date.month,
      date.day,
      date.hour,
      date.minute,
    );
    final scheduled = isScheduled && normalizedDate.isAfter(DateTime.now());

    _service.updateTransaction(
      id: id,
      title: title,
      amount: amount,
      type: _typeToStorage(type),
      category: category,
      date: normalizedDate,
      notes: notes,
      isScheduled: scheduled,
      sentiment: _sentimentToStorage(sentiment),
    );
    notifyListeners();
    return const TransactionValidationResult.success();
  }

  bool deleteTransaction(String id) {
    final deleted = _service.deleteTransaction(id);
    if (!deleted) {
      return false;
    }
    notifyListeners();
    return true;
  }

  double totalIncome(DateTimeRange range) {
    return summaryForRange(range).income;
  }

  double totalExpense(DateTimeRange range) {
    return summaryForRange(range).expenses;
  }

  List<TransactionItem> itemsInRange(DateTimeRange range) {
    return postedTransactions().where((item) {
      return !item.dateTime.isBefore(range.start) &&
          !item.dateTime.isAfter(range.end);
    }).toList();
  }

  TransactionValidationResult validateTransactionDate(
    DateTime selectedDate, {
    required bool allowFuture,
    DateTime? now,
  }) {
    final resolvedNow = now ?? DateTime.now();
    final selectedDay = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    final currentDay = DateTime(
      resolvedNow.year,
      resolvedNow.month,
      resolvedNow.day,
    );

    if (!allowFuture && selectedDay.isAfter(currentDay)) {
      return const TransactionValidationResult._(
        'Future transactions not allowed',
      );
    }

    return const TransactionValidationResult.success();
  }

  DateTimeRange currentWeekRange(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final weekdayOffset = today.weekday - DateTime.monday;
    final start = today.subtract(Duration(days: weekdayOffset));
    final end = start.add(const Duration(days: 6, hours: 23, minutes: 59));
    return DateTimeRange(start: start, end: end);
  }

  DateTimeRange previousWeekRange(DateTime now) {
    final current = currentWeekRange(now);
    final start = current.start.subtract(const Duration(days: 7));
    final end = current.start.subtract(const Duration(minutes: 1));
    return DateTimeRange(start: start, end: end);
  }

  DateTimeRange currentMonthRange(DateTime now) {
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 0, 23, 59);
    return DateTimeRange(start: start, end: end);
  }

  DateTimeRange previousMonthRange(DateTime now) {
    final start = DateTime(now.year, now.month - 1, 1);
    final end = DateTime(now.year, now.month, 0, 23, 59);
    return DateTimeRange(start: start, end: end);
  }

  static TransactionSummary _buildSummary(Iterable<TransactionItem> items) {
    var income = 0.0;
    var expenses = 0.0;

    for (final item in items) {
      if (item.income) {
        income += item.amountValue;
      } else {
        expenses += item.amountValue;
      }
    }

    return TransactionSummary(
      income: income,
      expenses: expenses,
    );
  }

  TransactionItem _mapModelToItem(TransactionModel model) {
    final income = model.income;
    final type = income ? TransactionType.income : TransactionType.expense;

    return TransactionItem(
      id: model.id,
      title: model.title,
      category: model.category,
      notes: model.notes,
      amountValue: model.amountValue,
      icon: _service.iconFor(
        category: model.category,
        income: income,
        iconKey: model.iconKey,
      ),
      type: type,
      dateTime: model.dateTime,
      isScheduled: model.isScheduled,
      sentiment: _sentimentFromStorage(model.sentiment),
    );
  }

}

const expenseCategories = ['Food', 'Travel', 'Shopping', 'Bills', 'Others'];
const incomeCategories = ['Salary', 'Freelance', 'Refund', 'Bonus', 'Others'];

String spendingSentimentLabel(SpendingSentiment sentiment) {
  return switch (sentiment) {
    SpendingSentiment.happy => 'Happy',
    SpendingSentiment.neutral => 'Neutral',
    SpendingSentiment.regret => 'Regret',
  };
}

IconData spendingSentimentIcon(SpendingSentiment sentiment) {
  return switch (sentiment) {
    SpendingSentiment.happy => Icons.sentiment_satisfied_rounded,
    SpendingSentiment.neutral => Icons.sentiment_neutral_rounded,
    SpendingSentiment.regret => Icons.sentiment_dissatisfied_rounded,
  };
}

String formatTransactionAmount(
  double amount, {
  required bool income,
  bool signed = true,
}) {
  final prefix = signed ? (income ? '+' : '-') : '';
  return '$prefix${formatCurrency(amount)}';
}

String formatCurrency(double amount) {
  final parts = amount.toStringAsFixed(2).split('.');
  final whole = parts.first;
  final decimals = parts.last;
  final chars = whole.split('').reversed.toList();
  final buffer = StringBuffer();

  for (var index = 0; index < chars.length; index++) {
    if (index > 0 && index % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(chars[index]);
  }

  final withCommas = buffer.toString().split('').reversed.join();
  return '${AppSettingsProvider.instance.currencySymbol}$withCommas.$decimals';
}

IconData categoryIcon(String category, TransactionType type) {
  if (type == TransactionType.income) {
    switch (category) {
      case 'Salary':
        return Icons.payments_rounded;
      case 'Freelance':
        return Icons.account_balance_wallet_rounded;
      case 'Refund':
        return Icons.receipt_long_rounded;
      case 'Bonus':
        return Icons.stars_rounded;
      default:
        return Icons.arrow_downward_rounded;
    }
  }

  switch (category) {
    case 'Food':
      return Icons.restaurant_rounded;
    case 'Travel':
      return Icons.directions_transit_rounded;
    case 'Shopping':
      return Icons.shopping_bag_rounded;
    case 'Bills':
      return Icons.receipt_rounded;
    default:
      return Icons.widgets_rounded;
  }
}

String _typeToStorage(TransactionType type) {
  return switch (type) {
    TransactionType.income => 'income',
    TransactionType.expense => 'expense',
  };
}

String _sentimentToStorage(SpendingSentiment sentiment) {
  return switch (sentiment) {
    SpendingSentiment.happy => 'happy',
    SpendingSentiment.neutral => 'neutral',
    SpendingSentiment.regret => 'regret',
  };
}

SpendingSentiment _sentimentFromStorage(String sentiment) {
  return switch (sentiment) {
    'happy' => SpendingSentiment.happy,
    'regret' => SpendingSentiment.regret,
    _ => SpendingSentiment.neutral,
  };
}
