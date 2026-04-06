import 'package:flutter/material.dart';

import 'package:stalkwise/core/app_theme.dart';
import 'package:stalkwise/features/transactions/transaction_data.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({
    super.key,
    this.existingItem,
  });

  final TransactionItem? existingItem;

  bool get isEditing => existingItem != null;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  TransactionType _selectedType = TransactionType.expense;
  late String _selectedCategory;
  late DateTime _selectedDate;
  SpendingSentiment _selectedSentiment = SpendingSentiment.neutral;
  bool _scheduleTransaction = false;

  @override
  void initState() {
    super.initState();
    final existingItem = widget.existingItem;
    _selectedDate = existingItem?.dateTime ?? DateTime.now();
    _selectedType = existingItem?.type ?? TransactionType.expense;
    _selectedCategory = existingItem?.category ??
        (_selectedType == TransactionType.income
            ? incomeCategories.first
            : expenseCategories.first);
    _scheduleTransaction =
        existingItem?.isScheduled == true && _selectedDate.isAfter(DateTime.now());
    _selectedSentiment = existingItem?.sentiment ?? SpendingSentiment.neutral;

    if (existingItem != null) {
      _titleController.text = existingItem.title;
      _amountController.text = existingItem.amountValue.toStringAsFixed(2);
      _notesController.text = existingItem.notes;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  List<String> get _categories =>
      _selectedType == TransactionType.income ? incomeCategories : expenseCategories;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppTheme.primary,
                  surface: AppTheme.card,
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null) return;
    setState(() {
      _selectedDate = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _selectedDate.hour,
        _selectedDate.minute,
      );
    });
  }

  void _showToast(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _saveTransaction() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (amount <= 0) {
      _showToast('Enter an amount greater than 0');
      return;
    }

    final store = TransactionStore.instance;
    final result = widget.isEditing
        ? store.updateTransaction(
            id: widget.existingItem!.id,
            title: _titleController.text,
            amount: amount,
            type: _selectedType,
            category: _selectedCategory,
            date: _selectedDate,
            notes: _notesController.text,
            isScheduled: _scheduleTransaction,
            sentiment: _selectedSentiment,
          )
        : store.addTransaction(
            title: _titleController.text,
            amount: amount,
            type: _selectedType,
            category: _selectedCategory,
            date: _selectedDate,
            notes: _notesController.text,
            isScheduled: _scheduleTransaction,
            sentiment: _selectedSentiment,
          );

    if (!result.isValid) {
      _showToast(result.errorMessage ?? 'Unable to save transaction');
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        title: Text(widget.isEditing ? 'Edit Transaction' : 'Add Transaction'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.28),
                      blurRadius: 24,
                      spreadRadius: -12,
                      offset: const Offset(0, 16),
                    ),
                    BoxShadow(
                      color: AppTheme.accentGlow.withOpacity(0.10),
                      blurRadius: 24,
                      spreadRadius: -18,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        widget.isEditing
                            ? 'Update this transaction'
                            : 'Create a new transaction',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.isEditing
                            ? 'Edit the amount, date, or category and keep every calculation in sync.'
                            : 'Add income or expense details and save them instantly.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 22),
                      _FieldLabel(label: 'Title / Name'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _titleController,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textPrimary,
                        ),
                        decoration: _inputDecoration('e.g. Grocery Basket'),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Title is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _FieldLabel(label: 'Amount'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textPrimary,
                        ),
                        decoration: _inputDecoration('0.00'),
                        validator: (value) {
                          final amount = double.tryParse(value?.trim() ?? '');
                          if (amount == null || amount <= 0) {
                            return 'Enter an amount greater than 0';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _FieldLabel(label: 'Type'),
                      const SizedBox(height: 8),
                      SegmentedButton<TransactionType>(
                        segments: const [
                          ButtonSegment(
                            value: TransactionType.expense,
                            label: Text('Expense'),
                            icon: Icon(Icons.arrow_upward_rounded),
                          ),
                          ButtonSegment(
                            value: TransactionType.income,
                            label: Text('Income'),
                            icon: Icon(Icons.arrow_downward_rounded),
                          ),
                        ],
                        selected: {_selectedType},
                        onSelectionChanged: (selection) {
                          setState(() {
                            _selectedType = selection.first;
                            _selectedCategory = _categories.first;
                            if (_selectedType == TransactionType.income) {
                              _selectedSentiment = SpendingSentiment.neutral;
                            }
                          });
                        },
                        style: ButtonStyle(
                          backgroundColor: MaterialStateProperty.resolveWith((states) {
                            if (states.contains(MaterialState.selected)) {
                              return AppTheme.primary.withOpacity(0.16);
                            }
                            return Colors.white.withOpacity(0.03);
                          }),
                          foregroundColor: MaterialStateProperty.all(AppTheme.textPrimary),
                        ),
                      ),
                      if (_selectedType == TransactionType.expense) ...[
                        const SizedBox(height: 16),
                        _FieldLabel(label: 'How did this spend feel?'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: SpendingSentiment.values.map((sentiment) {
                            final selected = _selectedSentiment == sentiment;
                            return ChoiceChip(
                              selected: selected,
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    spendingSentimentIcon(sentiment),
                                    size: 16,
                                    color: selected
                                        ? AppTheme.textPrimary
                                        : AppTheme.textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(spendingSentimentLabel(sentiment)),
                                ],
                              ),
                              labelStyle: theme.textTheme.labelMedium?.copyWith(
                                color: selected
                                    ? AppTheme.textPrimary
                                    : AppTheme.textSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                              selectedColor: AppTheme.primary.withOpacity(0.16),
                              backgroundColor: Colors.white.withOpacity(0.03),
                              side: BorderSide(
                                color: selected
                                    ? AppTheme.primary.withOpacity(0.24)
                                    : Colors.white.withOpacity(0.08),
                              ),
                              onSelected: (_) {
                                setState(() => _selectedSentiment = sentiment);
                              },
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 16),
                      _FieldLabel(label: 'Category'),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        dropdownColor: AppTheme.cardElevated,
                        decoration: _inputDecoration('Select category'),
                        items: _categories
                            .map(
                              (category) => DropdownMenuItem(
                                value: category,
                                child: Text(category),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _selectedCategory = value);
                        },
                      ),
                      const SizedBox(height: 16),
                      _FieldLabel(label: 'Date'),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(18),
                        child: InputDecorator(
                          decoration: _inputDecoration('Select date'),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 18,
                                color: AppTheme.textSecondary,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.03),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.white.withOpacity(0.06)),
                        ),
                        child: SwitchListTile.adaptive(
                          value: _scheduleTransaction,
                          activeColor: AppTheme.primary,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 2,
                          ),
                          title: Text(
                            'Schedule transaction',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            'Disabled by default. Turn on to allow future dates.',
                            style: theme.textTheme.bodySmall,
                          ),
                          onChanged: (value) {
                            setState(() => _scheduleTransaction = value);
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      _FieldLabel(label: 'Notes'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _notesController,
                        minLines: 3,
                        maxLines: 4,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textPrimary,
                        ),
                        decoration: _inputDecoration('Optional notes'),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saveTransaction,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: Text(
                            widget.isEditing ? 'Save Changes' : 'Save Transaction',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hintText) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: AppTheme.textSecondary),
      filled: true,
      fillColor: Colors.white.withOpacity(0.03),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.06)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: AppTheme.primary.withOpacity(0.38)),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: AppTheme.expense.withOpacity(0.45)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: AppTheme.expense.withOpacity(0.55)),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}
