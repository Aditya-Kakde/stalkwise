import 'package:flutter/material.dart';

import 'package:stalkwise/core/app_theme.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        title: const Text('Security'),
      ),
      body: Center(
        child: Text(
          'Security screen',
          style: theme.textTheme.bodyMedium,
        ),
      ),
    );
  }
}
