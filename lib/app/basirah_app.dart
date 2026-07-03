/// Root application widget.
///
/// Wires the Basirah theme and router together. Riverpod's `ProviderScope`
/// is created in `main.dart` (with the encrypted database override), so
/// this widget only needs to build `MaterialApp.router`.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';

class BasirahApp extends StatelessWidget {
  const BasirahApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
