import 'package:flutter/material.dart';

import 'package:stalkwise/core/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        title: const Text('Settings'),
      ),
      body: Center(
        child: Text(
          'Settings screen',
          style: theme.textTheme.bodyMedium,
        ),
      ),
    );
  }
}
