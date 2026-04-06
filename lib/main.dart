import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'features/auth/auth_store.dart';
import 'features/splash/hero_intro_screen.dart';
import 'providers/app_providers.dart';
import 'providers/app_settings_provider.dart';
import 'theme/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeProvider.instance.initialize();
  await AuthStore.instance.initialize();
  await AppSettingsProvider.instance.initialize();
  runApp(
    AppProviders(
      child: const StalkwiseApp(),
    ),
  );
}

class StalkwiseApp extends StatelessWidget {
  const StalkwiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, AppSettingsProvider>(
      builder: (context, themeProvider, settingsProvider, _) {
        return MaterialApp(
          title: 'Stalkwise',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          themeAnimationCurve: Curves.easeInOut,
          themeAnimationDuration: const Duration(milliseconds: 280),
          home: const HeroIntroScreen(),
        );
      },
    );
  }
}
