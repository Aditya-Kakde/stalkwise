import 'package:flutter/foundation.dart';

import 'package:stalkwise/features/savings/savings_store.dart';
import 'package:stalkwise/features/transactions/transaction_data.dart';
import 'package:stalkwise/models/insights_view_model.dart';
import 'package:stalkwise/services/insights_service.dart';

class InsightsProvider extends ChangeNotifier {
  InsightsProvider({
    required TransactionStore transactionStore,
    required SavingsStore savingsStore,
    InsightsService? service,
  })  : _transactionStore = transactionStore,
        _savingsStore = savingsStore,
        _service = service ?? InsightsService() {
    _transactionStore.addListener(_handleDependencyChange);
    _savingsStore.addListener(_handleDependencyChange);
    Future<void>.microtask(refresh);
  }

  final TransactionStore _transactionStore;
  final SavingsStore _savingsStore;
  final InsightsService _service;

  InsightsRange _selectedRange = InsightsRange.month;
  InsightsViewModel? _data;
  Object? _error;
  bool _isLoading = true;

  InsightsRange get selectedRange => _selectedRange;
  InsightsViewModel? get data => _data;
  Object? get error => _error;
  bool get isLoading => _isLoading;

  Future<void> refresh() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _data = await Future<InsightsViewModel>.microtask(
        () => _service.buildViewModel(
          range: _selectedRange,
          transactionStore: _transactionStore,
          savingsStore: _savingsStore,
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('[InsightsProvider] failed to load insights: $error');
      debugPrintStack(
        label: '[InsightsProvider] stack trace',
        stackTrace: stackTrace,
      );
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSelectedRange(InsightsRange range) {
    if (_selectedRange == range) {
      return;
    }

    _selectedRange = range;
    refresh();
  }

  void _handleDependencyChange() {
    refresh();
  }

  @override
  void dispose() {
    _transactionStore.removeListener(_handleDependencyChange);
    _savingsStore.removeListener(_handleDependencyChange);
    super.dispose();
  }
}
