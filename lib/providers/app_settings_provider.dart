import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppCurrency {
  inr(symbol: '\u20B9', code: 'INR'),
  usd(symbol: r'$', code: 'USD'),
  eur(symbol: '\u20AC', code: 'EUR'),
  gbp(symbol: '\u00A3', code: 'GBP');

  const AppCurrency({
    required this.symbol,
    required this.code,
  });

  final String symbol;
  final String code;
}

class AppSettingsProvider extends ChangeNotifier {
  AppSettingsProvider._();

  static const _currencyKey = 'app.currency';
  static const _biometricLockKey = 'app.biometric_lock';
  static final AppSettingsProvider instance = AppSettingsProvider._();

  AppCurrency _currency = AppCurrency.inr;
  bool _biometricLockEnabled = false;
  bool _initialized = false;

  AppCurrency get currency => _currency;
  String get currencySymbol => _currency.symbol;
  bool get biometricLockEnabled => _biometricLockEnabled;
  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final storedCurrency = prefs.getString(_currencyKey);
    final storedBiometricLock = prefs.getBool(_biometricLockKey);

    _currency = AppCurrency.values.firstWhere(
      (currency) => currency.code == storedCurrency,
      orElse: () => AppCurrency.inr,
    );
    _biometricLockEnabled = storedBiometricLock ?? false;
    _initialized = true;
    notifyListeners();
  }

  Future<void> setCurrency(AppCurrency currency) async {
    if (_currency == currency && _initialized) {
      notifyListeners();
      return;
    }

    _currency = currency;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, currency.code);
    _initialized = true;
    notifyListeners();
  }

  Future<void> setBiometricLockEnabled(bool enabled) async {
    if (_biometricLockEnabled == enabled && _initialized) {
      notifyListeners();
      return;
    }

    _biometricLockEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_biometricLockKey, enabled);
    _initialized = true;
    notifyListeners();
  }
}
