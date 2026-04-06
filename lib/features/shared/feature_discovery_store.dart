import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FeatureDiscoveryStore extends ChangeNotifier {
  FeatureDiscoveryStore._();

  static final FeatureDiscoveryStore instance = FeatureDiscoveryStore._();

  static const _homeAddHintKey = 'discovery.home.add_hint_seen';
  static const _homeInsightsHintKey = 'discovery.home.insights_hint_seen';
  static const _homeGoalHintKey = 'discovery.home.goal_hint_seen';

  bool _initialized = false;
  bool _homeAddHintSeen = false;
  bool _homeInsightsHintSeen = false;
  bool _homeGoalHintSeen = false;

  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    _homeAddHintSeen = prefs.getBool(_homeAddHintKey) ?? false;
    _homeInsightsHintSeen = prefs.getBool(_homeInsightsHintKey) ?? false;
    _homeGoalHintSeen = prefs.getBool(_homeGoalHintKey) ?? false;
    _initialized = true;
    notifyListeners();
  }

  bool showAddTransactionHint({
    required bool hasTransactions,
  }) {
    return !_homeAddHintSeen && !hasTransactions;
  }

  bool showInsightsHint({
    required bool hasTransactions,
  }) {
    return !_homeInsightsHintSeen && hasTransactions;
  }

  bool showGoalHint({
    required bool hasGoals,
  }) {
    return !_homeGoalHintSeen && !hasGoals;
  }

  Future<void> markAddTransactionHintSeen() async {
    _homeAddHintSeen = true;
    await _persist(_homeAddHintKey, true);
  }

  Future<void> markInsightsHintSeen() async {
    _homeInsightsHintSeen = true;
    await _persist(_homeInsightsHintKey, true);
  }

  Future<void> markGoalHintSeen() async {
    _homeGoalHintSeen = true;
    await _persist(_homeGoalHintKey, true);
  }

  Future<void> _persist(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
    notifyListeners();
  }
}
