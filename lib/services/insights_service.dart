import 'package:stalkwise/features/insights/insights_engine.dart';
import 'package:stalkwise/features/savings/savings_store.dart';
import 'package:stalkwise/features/transactions/transaction_data.dart';
import 'package:stalkwise/models/insights_view_model.dart';

class InsightsService {
  InsightsViewModel buildViewModel({
    required InsightsRange range,
    required TransactionStore transactionStore,
    required SavingsStore savingsStore,
    DateTime? now,
  }) {
    final resolvedNow = now ?? DateTime.now();
    final currentRange = range == InsightsRange.month
        ? transactionStore.currentMonthRange(resolvedNow)
        : transactionStore.currentWeekRange(resolvedNow);
    final previousRange = range == InsightsRange.month
        ? transactionStore.previousMonthRange(resolvedNow)
        : transactionStore.previousWeekRange(resolvedNow);

    final currentItems = transactionStore.itemsInRange(currentRange);
    final previousItems = transactionStore.itemsInRange(previousRange);
    final thisWeekItems = transactionStore.itemsInRange(
      transactionStore.currentWeekRange(resolvedNow),
    );
    final lastWeekItems = transactionStore.itemsInRange(
      transactionStore.previousWeekRange(resolvedNow),
    );
    final allPostedItems = transactionStore.postedTransactions(asOf: resolvedNow);
    final summary = transactionStore.summaryForRange(currentRange);
    final safeToSave = InsightsEngine.safeToSave(
      periodItems: currentItems,
      allItems: allPostedItems,
      balance: transactionStore.availableBalance,
      now: resolvedNow,
    );

    return InsightsViewModel(
      rangeLabel: range == InsightsRange.month ? 'This month' : 'This week',
      summary: summary,
      safeToSave: safeToSave,
      spendingFlow: InsightsEngine.spendingFlow(currentItems),
      smartInsights: InsightsEngine.smartInsights(
        currentItems: currentItems,
        previousItems: previousItems,
        periodLabel: range == InsightsRange.month ? 'month' : 'week',
      ),
      heatmap: InsightsEngine.categoryHeatmap(currentItems),
      roundUp: InsightsEngine.roundUpSimulation(currentItems),
      subscriptions: InsightsEngine.subscriptionRadar(allPostedItems),
      mood: InsightsEngine.spendingMood(currentItems),
      peerComparison: InsightsEngine.peerComparison(currentItems),
      alerts: InsightsEngine.priceDropAlerts(currentItems),
      weeklyComparison: InsightsEngine.weeklySpendingComparison(
        thisWeekItems: thisWeekItems,
        lastWeekItems: lastWeekItems,
      ),
      gamification: InsightsEngine.gamification(
        currentStreak: savingsStore.featuredGoal == null
            ? 0
            : savingsStore.currentStreak(savingsStore.featuredGoal!),
        bestStreak: savingsStore.bestStreakAcrossGoals(),
        totalSaved: savingsStore.totalSavedAcrossGoals(),
        activeGoals: savingsStore.goals.length,
      ),
      keyMessage: _buildKeyMessage(
        summary: summary,
        safeToSave: safeToSave,
      ),
    );
  }

  String _buildKeyMessage({
    required TransactionSummary summary,
    required SafeToSaveSnapshot safeToSave,
  }) {
    if (summary.income == 0) {
      return 'Add income transactions to unlock a reliable savings rate and safe-to-save guidance.';
    }

    if (safeToSave.safeToSave > 0) {
      final savingsAmount = formatCurrency(safeToSave.safeToSave);
      return '$savingsAmount is available to save today after covering expected spending.';
    }

    if (summary.balance > 0) {
      return 'Your remaining balance is likely needed for upcoming spending, so wait before moving more into savings.';
    }

    return 'Expenses are running ahead of income in this period, so tighten spending before adding new savings.';
  }
}
