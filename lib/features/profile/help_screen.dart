import 'package:flutter/material.dart';

import 'package:stalkwise/core/app_theme.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        title: const Text('Help Center'),
      ),
      body: Center(
        child: Text(
          'Help Center screen',
          style: theme.textTheme.bodyMedium,
        ),
      ),
    );
  }
}
