import 'package:stalkwise/data/models/transaction_model.dart';
import 'package:stalkwise/data/repositories/transaction_repository.dart';

class MockTransactionRepository implements TransactionRepository {
  MockTransactionRepository()
      : _transactions = List<TransactionModel>.from(_buildSeedTransactions());

  final List<TransactionModel> _transactions;

  @override
  List<TransactionModel> getTransactions() {
    return List<TransactionModel>.from(_transactions);
  }

  @override
  TransactionModel? getTransactionById(String id) {
    for (final transaction in _transactions) {
      if (transaction.id == id) {
        return transaction;
      }
    }
    return null;
  }

  @override
  void addTransaction(TransactionModel transaction) {
    _transactions.add(transaction);
  }

  @override
  bool updateTransaction(TransactionModel transaction) {
    final index = _transactions.indexWhere((item) => item.id == transaction.id);
    if (index == -1) {
      return false;
    }

    _transactions[index] = transaction;
    return true;
  }

  @override
  bool deleteTransaction(String id) {
    final index = _transactions.indexWhere((item) => item.id == id);
    if (index == -1) {
      return false;
    }

    _transactions.removeAt(index);
    return true;
  }
}

List<TransactionModel> _buildSeedTransactions() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  return [
    TransactionModel(
      id: 'coffee-run',
      title: 'Coffee Run',
      category: 'Food',
      notes: 'Morning coffee and a quick pastry before work.',
      amountValue: 8.40,
      type: 'expense',
      dateTime: today.add(const Duration(hours: 9, minutes: 10)),
      iconKey: 'local_cafe',
      sentiment: 'happy',
    ),
    TransactionModel(
      id: 'freelance-payout',
      title: 'Freelance Payout',
      category: 'Freelance',
      notes: 'April product design payout from SideGrid Studio.',
      amountValue: 820.00,
      type: 'income',
      dateTime: today.add(const Duration(hours: 14, minutes: 25)),
    ),
    TransactionModel(
      id: 'metro-topup',
      title: 'Metro Top Up',
      category: 'Travel',
      notes: 'Weekly commute card recharge.',
      amountValue: 26.00,
      type: 'expense',
      dateTime: today
          .subtract(const Duration(days: 1))
          .add(const Duration(hours: 8, minutes: 35)),
      iconKey: 'directions_transit',
      sentiment: 'neutral',
    ),
    TransactionModel(
      id: 'grocery-basket',
      title: 'Grocery Basket',
      category: 'Food',
      notes: 'Fresh produce, snacks, and household staples.',
      amountValue: 74.20,
      type: 'expense',
      dateTime: today
          .subtract(const Duration(days: 1))
          .add(const Duration(hours: 19, minutes: 5)),
      iconKey: 'shopping_basket',
      sentiment: 'happy',
    ),
    TransactionModel(
      id: 'rent-transfer',
      title: 'Rent Transfer',
      category: 'Bills',
      notes: 'Monthly apartment rent sent to landlord.',
      amountValue: 950.00,
      type: 'expense',
      dateTime: today
          .subtract(const Duration(days: 2))
          .add(const Duration(hours: 10, minutes: 15)),
      iconKey: 'home_work',
      sentiment: 'neutral',
    ),
    TransactionModel(
      id: 'salary-credit',
      title: 'Salary Credit',
      category: 'Salary',
      notes: 'Main payroll deposit cleared successfully.',
      amountValue: 3200.00,
      type: 'income',
      dateTime: today.subtract(const Duration(days: 3)).add(
            const Duration(hours: 9),
          ),
    ),
    TransactionModel(
      id: 'market-order',
      title: 'Market Order',
      category: 'Shopping',
      notes: 'Desk lamp and cable organizer from home essentials order.',
      amountValue: 46.90,
      type: 'expense',
      dateTime: today
          .subtract(const Duration(days: 4))
          .add(const Duration(hours: 16, minutes: 40)),
      iconKey: 'shopping_bag',
      sentiment: 'regret',
    ),
    TransactionModel(
      id: 'streaming-refund',
      title: 'Streaming Refund',
      category: 'Refund',
      notes: 'Subscription correction credit from the last billing cycle.',
      amountValue: 12.99,
      type: 'income',
      dateTime: today
          .subtract(const Duration(days: 5))
          .add(const Duration(hours: 11, minutes: 20)),
      iconKey: 'subscriptions',
    ),
  ];
}
