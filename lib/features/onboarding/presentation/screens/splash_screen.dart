import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_settings_keys.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    Timer(const Duration(milliseconds: 2600), () {
      if (mounted) {
        _routeNext();
      }
    });
  }

  Future<void> _routeNext() async {
    try {
      final String? onboardingCompleted =
          await ref.read(appSettingsDaoProvider).getValue(AppSettingsKeys.onboardingCompleted);

      if (!mounted) return;

      if (onboardingCompleted != 'true') {
        context.go(RouteNames.onboarding);
      } else {
        final bool lockEnabled = await ref.read(appLockServiceProvider).isAppLockEnabled();
        if (!mounted) return;
        context.go(lockEnabled ? RouteNames.lock : RouteNames.home);
      }
    } catch (_) {
      // Safe fallback
      if (mounted) {
        context.go(RouteNames.onboarding);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool reducedMotion =
        ref.watch(appSettingValueProvider(AppSettingsKeys.reducedMotionEnabled)).value == 'true';

    Widget logo = Image.asset(
      'assets/images/logo.png',
      width: 180,
      height: 180,
    );

    Widget slogan = Text(
      'SEE. DEBUG. REWIRE.',
      style: AppTypography.titleMedium.copyWith(
        color: AppColors.primary,
        letterSpacing: 4.0,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );

    if (!reducedMotion) {
      logo = logo
          .animate()
          .fadeIn(duration: 800.ms, curve: Curves.easeOut)
          .scale(
            begin: const Offset(0.85, 0.85),
            end: const Offset(1.0, 1.0),
            duration: 800.ms,
            curve: Curves.easeOutCirc,
          );

      slogan = slogan
          .animate(delay: 500.ms)
          .fadeIn(duration: 600.ms, curve: Curves.easeOut)
          .slideY(begin: 0.15, end: 0.0, duration: 600.ms, curve: Curves.easeOutCubic);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            logo,
            const SizedBox(height: AppSpacing.lg),
            slogan,
          ],
        ),
      ),
    );
  }
}
