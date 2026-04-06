import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:stalkwise/core/app_motion.dart';
import 'package:stalkwise/core/app_theme.dart';
import 'package:stalkwise/features/transactions/transaction_data.dart';
import 'package:stalkwise/features/transactions/transaction_detail_screen.dart';

enum _TransactionFilter { all, income, expense }

enum _TransactionSort { latest, oldest }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  _TransactionFilter _selectedFilter = _TransactionFilter.all;
  _TransactionSort _selectedSort = _TransactionSort.latest;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TransactionItem> _visibleTransactions(DateTime now) {
    final query = _query.trim().toLowerCase();
    final items = TransactionStore.instance.transactions.where((item) {
      final matchesFilter = switch (_selectedFilter) {
        _TransactionFilter.all => true,
        _TransactionFilter.income => item.income,
        _TransactionFilter.expense => !item.income,
      };

      if (!matchesFilter) {
        return false;
      }

      if (query.isEmpty) {
        return true;
      }

      final haystack = [
        item.title,
        item.category,
        item.notes,
        item.amount,
      ].join(' ').toLowerCase();

      return haystack.contains(query);
    }).toList();

    items.sort((first, second) {
      if (_selectedSort == _TransactionSort.latest) {
        return second.dateTime.compareTo(first.dateTime);
      }
      return first.dateTime.compareTo(second.dateTime);
    });

    return items;
  }

  List<_TransactionGroup> _groupTransactions(
    List<TransactionItem> items,
    DateTime now,
  ) {
    final groups = <String, _TransactionGroupBucket>{};

    for (final item in items) {
      final descriptor = _groupDescriptor(item.dateTime, now);
      groups.putIfAbsent(
        descriptor.key,
        () => _TransactionGroupBucket(
          label: descriptor.label,
          kind: descriptor.kind,
          anchorDate: descriptor.anchorDate,
        ),
      ).items.add(item);
    }

    final result = groups.values
        .map(
          (group) => _TransactionGroup(
            label: group.label,
            kind: group.kind,
            anchorDate: group.anchorDate,
            items: List<TransactionItem>.from(group.items)
              ..sort((first, second) {
                if (_selectedSort == _TransactionSort.latest) {
                  return second.dateTime.compareTo(first.dateTime);
                }
                return first.dateTime.compareTo(second.dateTime);
              }),
          ),
        )
        .toList();

    result.sort((first, second) {
      if (_selectedSort == _TransactionSort.latest) {
        final firstPriority = first.kind.latestPriority;
        final secondPriority = second.kind.latestPriority;
        if (firstPriority != secondPriority) {
          return firstPriority.compareTo(secondPriority);
        }
        return second.anchorDate.compareTo(first.anchorDate);
      }

      final firstPriority = first.kind.oldestPriority;
      final secondPriority = second.kind.oldestPriority;
      if (firstPriority != secondPriority) {
        return firstPriority.compareTo(secondPriority);
      }
      return first.anchorDate.compareTo(second.anchorDate);
    });

    return result;
  }

  _TransactionGroupDescriptor _groupDescriptor(DateTime value, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final itemDay = DateTime(value.year, value.month, value.day);
    final daysAgo = today.difference(itemDay).inDays;

    if (daysAgo == 0) {
      return _TransactionGroupDescriptor(
        key: 'today',
        label: 'Today',
        kind: _TransactionGroupKind.today,
        anchorDate: itemDay,
      );
    }
    if (daysAgo == 1) {
      return _TransactionGroupDescriptor(
        key: 'yesterday',
        label: 'Yesterday',
        kind: _TransactionGroupKind.yesterday,
        anchorDate: itemDay,
      );
    }
    if (daysAgo < 7) {
      return _TransactionGroupDescriptor(
        key: 'this-week',
        label: 'This Week',
        kind: _TransactionGroupKind.thisWeek,
        anchorDate: itemDay,
      );
    }
    final key =
        'date-${itemDay.year}-${itemDay.month.toString().padLeft(2, '0')}-${itemDay.day.toString().padLeft(2, '0')}';
    return _TransactionGroupDescriptor(
      key: key,
      label: _formatCalendarDate(value, now),
      kind: _TransactionGroupKind.olderDate,
      anchorDate: itemDay,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: TransactionStore.instance,
          builder: (context, child) {
            final now = DateTime.now();
            final transactions = _visibleTransactions(now);
            final groups = _groupTransactions(transactions, now);
            final hasActiveFilters = _query.trim().isNotEmpty ||
                _selectedFilter != _TransactionFilter.all;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Transactions',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Search, sort, and review every money movement with cleaner context.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  _GlassPanel(
                    borderRadius: 24,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textPrimary,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: AppTheme.textSecondary,
                        ),
                        hintText: 'Search transactions, categories, or notes',
                        hintStyle: theme.textTheme.bodyMedium,
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: Icon(
                                  Icons.close_rounded,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _FilterOptionChip(
                        label: 'All',
                        selected: _selectedFilter == _TransactionFilter.all,
                        onTap: () => setState(
                          () => _selectedFilter = _TransactionFilter.all,
                        ),
                      ),
                      _FilterOptionChip(
                        label: 'Income',
                        selected: _selectedFilter == _TransactionFilter.income,
                        onTap: () => setState(
                          () => _selectedFilter = _TransactionFilter.income,
                        ),
                      ),
                      _FilterOptionChip(
                        label: 'Expense',
                        selected: _selectedFilter == _TransactionFilter.expense,
                        onTap: () => setState(
                          () => _selectedFilter = _TransactionFilter.expense,
                        ),
                      ),
                      _SortToggle(
                        selected: _selectedSort,
                        onChanged: (value) {
                          setState(() => _selectedSort = value);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (groups.isEmpty)
                    _EmptyTransactionsState(
                      isFiltered: hasActiveFilters,
                    )
                  else
                    ...() {
                      var runningIndex = 0;
                      return groups.map(
                        (group) {
                          final section = Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: _TransactionSection(
                          group: group,
                          now: now,
                          startIndex: runningIndex,
                        ),
                      );
                          runningIndex += group.items.length;
                          return section;
                        },
                      );
                    }(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 28,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.06),
                Colors.white.withOpacity(0.02),
              ],
            ),
            color: AppTheme.card.withOpacity(0.82),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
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
          child: child,
        ),
      ),
    );
  }
}

class _FilterOptionChip extends StatelessWidget {
  const _FilterOptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.primary.withOpacity(0.16)
                : Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? AppTheme.primary.withOpacity(0.24)
                  : Colors.white.withOpacity(0.06),
            ),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _SortToggle extends StatelessWidget {
  const _SortToggle({
    required this.selected,
    required this.onChanged,
  });

  final _TransactionSort selected;
  final ValueChanged<_TransactionSort> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SortToggleButton(
            label: 'Latest',
            selected: selected == _TransactionSort.latest,
            onTap: () => onChanged(_TransactionSort.latest),
          ),
          const SizedBox(width: 6),
          _SortToggleButton(
            label: 'Oldest',
            selected: selected == _TransactionSort.oldest,
            onTap: () => onChanged(_TransactionSort.oldest),
          ),
        ],
      ),
    );
  }
}

class _SortToggleButton extends StatelessWidget {
  const _SortToggleButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.primary.withOpacity(0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _TransactionSection extends StatelessWidget {
  const _TransactionSection({
    required this.group,
    required this.now,
    required this.startIndex,
  });

  final _TransactionGroup group;
  final DateTime now;
  final int startIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              group.label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 1,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _GlassPanel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var index = 0; index < group.items.length; index++)
                _SwipeToDeleteTransactionCard(
                  key: ValueKey(group.items[index].id),
                  item: group.items[index],
                  now: now,
                  showDivider: index > 0,
                  revealIndex: startIndex + index,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SwipeToDeleteTransactionCard extends StatelessWidget {
  const _SwipeToDeleteTransactionCard({
    super.key,
    required this.item,
    required this.now,
    required this.showDivider,
    required this.revealIndex,
  });

  final TransactionItem item;
  final DateTime now;
  final bool showDivider;
  final int revealIndex;

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.card,
          title: const Text('Delete transaction?'),
          content: const Text(
            'Are you sure you want to delete this transaction?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                'Delete',
                style: TextStyle(color: AppTheme.expense),
              ),
            ),
          ],
        );
      },
    );
  }

  void _deleteTransaction() {
    TransactionStore.instance.deleteTransaction(item.id);
  }

  @override
  Widget build(BuildContext context) {
    return AppReveal(
      key: ValueKey('reveal-${item.id}'),
      delay: Duration(milliseconds: revealIndex * 36),
      child: Dismissible(
        key: ValueKey(item.id),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) => _confirmDelete(context),
        onDismissed: (_) => _deleteTransaction(),
        background: const _DeleteTransactionBackground(),
        secondaryBackground: const _DeleteTransactionBackground(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showDivider)
              Divider(
                height: 1,
                thickness: 1,
                indent: 84,
                endIndent: 18,
                color: Colors.white.withOpacity(0.06),
              ),
            _TransactionCard(
              item: item,
              now: now,
            ),
          ],
        ),
      ),
    );
  }
}

class _DeleteTransactionBackground extends StatelessWidget {
  const _DeleteTransactionBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppTheme.expense.withOpacity(0.16),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppTheme.expense.withOpacity(0.28),
        ),
      ),
      alignment: Alignment.centerRight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Icon(
            Icons.delete_outline_rounded,
            color: AppTheme.expense,
          ),
          const SizedBox(width: 8),
          Text(
            'Delete',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppTheme.expense,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({
    required this.item,
    required this.now,
  });

  final TransactionItem item;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            PageRouteBuilder<void>(
              pageBuilder: (context, animation, secondaryAnimation) {
                return FadeTransition(
                  opacity: animation,
                  child: TransactionDetailScreen(item: item),
                );
              },
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                final curved = CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                );
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.04),
                    end: Offset.zero,
                  ).animate(curved),
                  child: FadeTransition(
                    opacity: curved,
                    child: child,
                  ),
                );
              },
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: 'transaction-icon-${item.id}',
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: item.income
                        ? AppTheme.income.withOpacity(0.14)
                        : AppTheme.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: (item.income ? AppTheme.income : AppTheme.primary)
                          .withOpacity(0.18),
                    ),
                  ),
                  child: Icon(
                    item.icon,
                    size: 22,
                    color: item.income ? AppTheme.income : const Color(0xFF8EE9BC),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          item.amount,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color:
                                item.income ? AppTheme.income : AppTheme.expense,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${item.category} • ${_formatInlineStamp(item.dateTime, now)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white.withOpacity(0.32),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyTransactionsState extends StatelessWidget {
  const _EmptyTransactionsState({
    required this.isFiltered,
  });

  final bool isFiltered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _GlassPanel(
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primary.withOpacity(0.14),
              border: Border.all(color: AppTheme.primary.withOpacity(0.18)),
            ),
            child: const Icon(
              Icons.manage_search_rounded,
              color: Color(0xFF8EE9BC),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isFiltered ? 'No matching transactions' : 'No transactions yet',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isFiltered
                ? 'Try a different search term or switch the filter to widen the results.'
                : 'Add a transaction to start tracking your money movement.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _TransactionGroup {
  const _TransactionGroup({
    required this.label,
    required this.kind,
    required this.anchorDate,
    required this.items,
  });

  final String label;
  final _TransactionGroupKind kind;
  final DateTime anchorDate;
  final List<TransactionItem> items;
}

class _TransactionGroupBucket {
  _TransactionGroupBucket({
    required this.label,
    required this.kind,
    required this.anchorDate,
  });

  final String label;
  final _TransactionGroupKind kind;
  final DateTime anchorDate;
  final List<TransactionItem> items = [];
}

class _TransactionGroupDescriptor {
  const _TransactionGroupDescriptor({
    required this.key,
    required this.label,
    required this.kind,
    required this.anchorDate,
  });

  final String key;
  final String label;
  final _TransactionGroupKind kind;
  final DateTime anchorDate;
}

enum _TransactionGroupKind {
  today,
  yesterday,
  thisWeek,
  olderDate;

  int get latestPriority => switch (this) {
        _TransactionGroupKind.today => 0,
        _TransactionGroupKind.yesterday => 1,
        _TransactionGroupKind.thisWeek => 2,
        _TransactionGroupKind.olderDate => 3,
      };

  int get oldestPriority => switch (this) {
        _TransactionGroupKind.olderDate => 0,
        _TransactionGroupKind.thisWeek => 1,
        _TransactionGroupKind.yesterday => 2,
        _TransactionGroupKind.today => 3,
      };
}

String _formatInlineStamp(DateTime value, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final itemDay = DateTime(value.year, value.month, value.day);
  final daysAgo = today.difference(itemDay).inDays;

  if (daysAgo == 0) {
    return 'Today, ${_formatTime(value)}';
  }
  if (daysAgo == 1) {
    return 'Yesterday, ${_formatTime(value)}';
  }

  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return '${weekdays[value.weekday - 1]}, ${_formatTime(value)}';
}

String _formatCalendarDate(DateTime value, DateTime now) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final base = '${months[value.month - 1]} ${value.day}';
  if (value.year == now.year) {
    return base;
  }
  return '$base, ${value.year}';
}

String _formatTime(DateTime value) {
  final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
  final minute = value.minute.toString().padLeft(2, '0');
  final suffix = value.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $suffix';
}
