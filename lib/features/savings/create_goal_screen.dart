import 'package:flutter/material.dart';

import 'package:stalkwise/core/app_theme.dart';
import 'package:stalkwise/features/savings/savings_models.dart';
import 'package:stalkwise/features/savings/savings_store.dart';
import 'package:stalkwise/features/transactions/transaction_data.dart';

class CreateGoalScreen extends StatefulWidget {
  const CreateGoalScreen({super.key});

  @override
  State<CreateGoalScreen> createState() => _CreateGoalScreenState();
}

class _CreateGoalScreenState extends State<CreateGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _targetController = TextEditingController();
  final _contributionController = TextEditingController();
  final _motivationController = TextEditingController();
  final _customCategoryController = TextEditingController();

  SavingsFrequency _selectedFrequency = SavingsFrequency.weekly;
  String? _selectedCategory;
  bool _remindersEnabled = true;

  @override
  void initState() {
    super.initState();
    _selectedCategory = SavingsStore.instance.categories.first;
    _syncContributionSuggestion();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    _contributionController.dispose();
    _motivationController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  double get _targetAmount => double.tryParse(_targetController.text.trim()) ?? 0;

  double get _suggestedAmount => SavingsStore.instance.suggestedPerPeriodFor(
        targetAmount: _targetAmount <= 0 ? 0 : _targetAmount,
        frequency: _selectedFrequency,
      );

  void _syncContributionSuggestion() {
    if (_contributionController.text.trim().isNotEmpty) {
      return;
    }
    if (_suggestedAmount <= 0) {
      return;
    }
    _contributionController.text = _suggestedAmount.toStringAsFixed(0);
  }

  void _saveGoal() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final customCategory = _customCategoryController.text.trim();
    final category = customCategory.isNotEmpty
        ? customCategory
        : (_selectedCategory ?? SavingsStore.instance.categories.first);

    SavingsStore.instance.createGoal(
      title: _titleController.text,
      targetAmount: _targetAmount,
      contributionAmount:
          double.tryParse(_contributionController.text.trim()) ?? _suggestedAmount,
      motivation: _motivationController.text,
      category: category,
      frequency: _selectedFrequency,
      remindersEnabled: _remindersEnabled,
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        title: const Text('Create Savings Goal'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Build a saving habit with a clear target',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Set the goal, choose the cadence, and let the app suggest the saving pace.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 22),
                    _StepCard(
                      step: '01',
                      title: 'Goal Basics',
                      subtitle: 'Anchor the habit around a concrete outcome.',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _FieldLabel(label: 'Goal title'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _titleController,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textPrimary,
                            ),
                            decoration: _inputDecoration('e.g. Dream House'),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a goal title';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          _FieldLabel(label: 'Target amount'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _targetController,
                            keyboardType:
                                const TextInputType.numberWithOptions(decimal: true),
                            onChanged: (_) {
                              setState(_syncContributionSuggestion);
                            },
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textPrimary,
                            ),
                            decoration: _inputDecoration('0.00', prefixText: '\u20B9 '),
                            validator: (value) {
                              final amount = double.tryParse(value?.trim() ?? '');
                              if (amount == null || amount <= 0) {
                                return 'Enter a target amount greater than 0';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          _FieldLabel(label: 'Reason / motivation'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _motivationController,
                            minLines: 3,
                            maxLines: 4,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textPrimary,
                            ),
                            decoration: _inputDecoration(
                              'Why does this goal matter to you?',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _StepCard(
                      step: '02',
                      title: 'Category & Cadence',
                      subtitle: 'Keep it organized and choose the rhythm you can sustain.',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _FieldLabel(label: 'Category'),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: SavingsStore.instance.categories
                                .map(
                                  (category) => ChoiceChip(
                                    label: Text(category),
                                    selected: _selectedCategory == category &&
                                        _customCategoryController.text.trim().isEmpty,
                                    onSelected: (_) {
                                      setState(() {
                                        _selectedCategory = category;
                                        _customCategoryController.clear();
                                      });
                                    },
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _customCategoryController,
                            onChanged: (_) => setState(() {}),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textPrimary,
                            ),
                            decoration: _inputDecoration('Or create a custom category'),
                          ),
                          const SizedBox(height: 18),
                          _FieldLabel(label: 'Saving frequency'),
                          const SizedBox(height: 10),
                          SegmentedButton<SavingsFrequency>(
                            segments: const [
                              ButtonSegment(
                                value: SavingsFrequency.daily,
                                label: Text('Daily'),
                              ),
                              ButtonSegment(
                                value: SavingsFrequency.weekly,
                                label: Text('Weekly'),
                              ),
                              ButtonSegment(
                                value: SavingsFrequency.monthly,
                                label: Text('Monthly'),
                              ),
                            ],
                            selected: {_selectedFrequency},
                            onSelectionChanged: (selection) {
                              setState(() {
                                _selectedFrequency = selection.first;
                                _syncContributionSuggestion();
                              });
                            },
                            style: ButtonStyle(
                              backgroundColor: MaterialStateProperty.resolveWith((states) {
                                if (states.contains(MaterialState.selected)) {
                                  return AppTheme.primary.withOpacity(0.18);
                                }
                                return Colors.white.withOpacity(0.03);
                              }),
                              foregroundColor:
                                  MaterialStateProperty.all(AppTheme.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _StepCard(
                      step: '03',
                      title: 'Habit Engine',
                      subtitle: 'See the saving pace and enable reminders for consistency.',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppTheme.primary.withOpacity(0.16),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Suggested per-period saving',
                                  style: theme.textTheme.bodySmall,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  formatCurrency(_suggestedAmount),
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Recommended ${SavingsStore.instance.frequencyLabel(_selectedFrequency).toLowerCase()} pace for this goal.',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _FieldLabel(label: 'Planned contribution amount'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _contributionController,
                            keyboardType:
                                const TextInputType.numberWithOptions(decimal: true),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textPrimary,
                            ),
                            decoration: _inputDecoration(
                              _suggestedAmount <= 0
                                  ? '0.00'
                                  : _suggestedAmount.toStringAsFixed(0),
                              prefixText: '\u20B9 ',
                            ),
                            validator: (value) {
                              final amount = double.tryParse(value?.trim() ?? '');
                              if (amount == null || amount <= 0) {
                                return 'Enter a contribution amount greater than 0';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          SwitchListTile(
                            value: _remindersEnabled,
                            onChanged: (value) {
                              setState(() => _remindersEnabled = value);
                            },
                            contentPadding: EdgeInsets.zero,
                            activeColor: AppTheme.primary,
                            title: Text(
                              'Enable reminders',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              'UI-only reminders based on your chosen saving frequency.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveGoal,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Text(
                          'Create Goal',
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
    );
  }

  InputDecoration _inputDecoration(
    String hintText, {
    String? prefixText,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixText: prefixText,
      prefixStyle: TextStyle(
        color: AppTheme.textPrimary,
        fontWeight: FontWeight.w700,
      ),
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

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String step;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primary.withOpacity(0.14),
                  border: Border.all(color: AppTheme.primary.withOpacity(0.18)),
                ),
                child: Center(
                  child: Text(
                    step,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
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


