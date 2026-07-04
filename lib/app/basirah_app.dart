/// Root application widget.
///
/// Wires the Basirah theme and router together, and (plan section 9, "Add
/// app lock flow") observes app lifecycle transitions so the app locks
/// itself again after returning from the background once the user's
/// configured auto-lock duration has elapsed. Riverpod's `ProviderScope`
/// is created in `app_bootstrapper.dart` (with the encrypted database
/// override), so this widget can freely `ref.watch`/`ref.read`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_settings_keys.dart';
import '../core/providers/core_providers.dart';
import '../core/security/app_lock_service.dart';
import '../core/theme/app_theme.dart';
import 'lifecycle/app_lifecycle_observer.dart';
import 'router/route_names.dart';

class BasirahApp extends ConsumerStatefulWidget {
  const BasirahApp({super.key, required this.router});

  final GoRouter router;

  @override
  ConsumerState<BasirahApp> createState() => _BasirahAppState();
}

class _BasirahAppState extends ConsumerState<BasirahApp> {
  late final AppLifecycleObserver _observer;
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    _observer = AppLifecycleObserver(onStateChanged: _handleLifecycleChange);
    WidgetsBinding.instance.addObserver(_observer);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_observer);
    super.dispose();
  }

  Future<void> _handleLifecycleChange(AppLifecycleState state) async {
    final AppLockService appLockService = ref.read(appLockServiceProvider);
    final bool enabled = await appLockService.isAppLockEnabled();
    if (!enabled) {
      return;
    }

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        _backgroundedAt ??= DateTime.now();
      case AppLifecycleState.resumed:
        final DateTime? backgroundedAt = _backgroundedAt;
        _backgroundedAt = null;
        if (backgroundedAt == null) {
          return;
        }
        final AutoLockDuration autoLock = await appLockService.getAutoLockDuration();
        if (DateTime.now().difference(backgroundedAt) >= autoLock.duration) {
          final String current = widget.router.routeInformationProvider.value.uri.path;
          if (current != RouteNames.lock && current != RouteNames.onboarding) {
            widget.router.go(RouteNames.lock);
          }
        }
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool reducedMotion =
        ref.watch(appSettingValueProvider(AppSettingsKeys.reducedMotionEnabled)).value == 'true';

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(reducedMotion: reducedMotion),
      routerConfig: widget.router,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        FlutterQuillLocalizations.delegate,
      ],
      supportedLocales: const <Locale>[
        Locale('en', ''),
      ],
    );
  }
}
