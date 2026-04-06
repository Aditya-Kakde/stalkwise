import 'package:flutter/material.dart';

import 'package:stalkwise/data/models/transaction_model.dart';
import 'package:stalkwise/data/repositories/mock_transaction_repository.dart';
import 'package:stalkwise/data/repositories/transaction_repository.dart';

class TransactionService {
  TransactionService({
    TransactionRepository? repository,
  }) : _repository = repository ?? MockTransactionRepository();

  final TransactionRepository _repository;

  List<TransactionModel> getTransactions() {
    final transactions = _repository.getTransactions()
      ..sort((first, second) => second.dateTime.compareTo(first.dateTime));
    return transactions;
  }

  List<TransactionModel> getPostedTransactions({DateTime? asOf}) {
    final resolvedAsOf = asOf ?? DateTime.now();
    return getTransactions()
        .where((item) => !item.dateTime.isAfter(resolvedAsOf))
        .toList();
  }

  TransactionModel? getTransactionById(String id) {
    return _repository.getTransactionById(id);
  }

  void addTransaction({
    required String title,
    required double amount,
    required String type,
    required String category,
    required DateTime date,
    String notes = '',
    bool isScheduled = false,
    String sentiment = 'neutral',
  }) {
    _repository.addTransaction(
      TransactionModel(
        id: 'txn-${DateTime.now().microsecondsSinceEpoch}',
        title: title.trim(),
        category: category.trim().isEmpty ? 'Others' : category.trim(),
        notes: notes.trim(),
        amountValue: amount,
        type: type,
        dateTime: date,
        isScheduled: isScheduled,
        sentiment: type == 'income' ? 'neutral' : sentiment,
      ),
    );
  }

  bool updateTransaction({
    required String id,
    required String title,
    required double amount,
    required String type,
    required String category,
    required DateTime date,
    String notes = '',
    bool isScheduled = false,
    String sentiment = 'neutral',
  }) {
    final existing = _repository.getTransactionById(id);
    if (existing == null) {
      return false;
    }

    return _repository.updateTransaction(
      existing.copyWith(
        title: title.trim(),
        category: category.trim().isEmpty ? 'Others' : category.trim(),
        notes: notes.trim(),
        amountValue: amount,
        type: type,
        dateTime: date,
        isScheduled: isScheduled,
        sentiment: type == 'income' ? 'neutral' : sentiment,
      ),
    );
  }

  bool deleteTransaction(String id) {
    return _repository.deleteTransaction(id);
  }

  IconData iconFor({
    required String category,
    required bool income,
    String? iconKey,
  }) {
    switch (iconKey) {
      case 'local_cafe':
        return Icons.local_cafe_rounded;
      case 'shopping_basket':
        return Icons.shopping_basket_rounded;
      case 'home_work':
        return Icons.home_work_rounded;
      case 'subscriptions':
        return Icons.subscriptions_rounded;
      case 'shopping_bag':
        return Icons.shopping_bag_rounded;
      case 'directions_transit':
        return Icons.directions_transit_rounded;
    }

    if (income) {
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
}
