import 'package:stalkwise/features/insights/insights_engine.dart';
import 'package:stalkwise/features/transactions/transaction_data.dart';

enum InsightsRange { week, month }

class InsightsViewModel {
  const InsightsViewModel({
    required this.rangeLabel,
    required this.summary,
    required this.safeToSave,
    required this.spendingFlow,
    required this.smartInsights,
    required this.heatmap,
    required this.roundUp,
    required this.subscriptions,
    required this.mood,
    required this.peerComparison,
    required this.alerts,
    required this.weeklyComparison,
    required this.gamification,
    required this.keyMessage,
  });

  final String rangeLabel;
  final TransactionSummary summary;
  final SafeToSaveSnapshot safeToSave;
  final SpendingFlowSnapshot spendingFlow;
  final List<SmartInsightItem> smartInsights;
  final List<CategoryHeatmapEntry> heatmap;
  final RoundUpSimulationSnapshot roundUp;
  final SubscriptionRadarSnapshot subscriptions;
  final SpendingMoodSnapshot mood;
  final PeerComparisonInsight? peerComparison;
  final List<PriceDropAlert> alerts;
  final WeeklySpendingComparisonSnapshot weeklyComparison;
  final GamificationSnapshot gamification;
  final String keyMessage;

  bool get isEmpty => summary.income == 0 && summary.expenses == 0;
}
