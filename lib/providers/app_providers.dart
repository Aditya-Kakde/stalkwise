import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:stalkwise/features/auth/auth_store.dart';
import 'package:stalkwise/features/savings/savings_store.dart';
import 'package:stalkwise/features/transactions/transaction_data.dart';
import 'package:stalkwise/providers/app_settings_provider.dart';
import 'package:stalkwise/providers/insights_provider.dart';
import 'package:stalkwise/theme/theme_provider.dart';

class AppProviders extends StatelessWidget {
  const AppProviders({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(
          value: ThemeProvider.instance,
        ),
        ChangeNotifierProvider<AuthStore>.value(
          value: AuthStore.instance,
        ),
        ChangeNotifierProvider<AppSettingsProvider>.value(
          value: AppSettingsProvider.instance,
        ),
        ChangeNotifierProvider<TransactionStore>.value(
          value: TransactionStore.instance,
        ),
        ChangeNotifierProvider<SavingsStore>.value(
          value: SavingsStore.instance,
        ),
        ChangeNotifierProvider<InsightsProvider>(
          create: (context) => InsightsProvider(
            transactionStore: context.read<TransactionStore>(),
            savingsStore: context.read<SavingsStore>(),
          ),
        ),
      ],
      child: child,
    );
  }
}
