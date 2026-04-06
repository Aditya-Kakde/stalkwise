import 'package:stalkwise/data/models/transaction_model.dart';

abstract class TransactionRepository {
  List<TransactionModel> getTransactions();

  TransactionModel? getTransactionById(String id);

  void addTransaction(TransactionModel transaction);

  bool updateTransaction(TransactionModel transaction);

  bool deleteTransaction(String id);
}
