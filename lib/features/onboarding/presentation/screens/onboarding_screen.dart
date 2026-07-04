/// Onboarding flow (plan section 7.2).
///
/// Steps: Welcome -> Philosophy -> Privacy -> Security setup -> End-of-day
/// time -> Backup explanation -> Finish. Kept short per the plan's UX rule;
/// every choice here can be revisited later in Settings.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;
  static const int _pageCount = 6;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_pageIndex == _pageCount - 1) {
      _finish();
      return;
    }
    _pageController.nextPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
  }

  Future<void> _finish() async {
    await ref.read(onboardingControllerProvider.notifier).completeOnboarding();
    if (mounted) {
      context.go(RouteNames.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const SizedBox(height: AppSpacing.md),
            _PageDots(count: _pageCount, index: _pageIndex),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (int index) => setState(() => _pageIndex = index),
                children: const <Widget>[
                  _WelcomeStep(),
                  _PhilosophyStep(),
                  _PrivacyStep(),
                  _SecurityStep(),
                  _EndOfDayStep(),
                  _BackupStep(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: BasirahPrimaryButton(
                label: _pageIndex == _pageCount - 1 ? 'Get started' : 'Continue',
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(count, (int i) {
        final bool active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          height: 6,
          width: active ? 20 : 6,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.border,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

class _StepScaffold extends StatelessWidget {
  const _StepScaffold({
    this.icon,
    this.image,
    required this.title,
    required this.body,
    this.child,
  });

  final IconData? icon;
  final Widget? image;
  final String title;
  final String body;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          ?image,
          if (icon != null && image == null) Icon(icon!, size: 40, color: AppColors.primary),
          const SizedBox(height: AppSpacing.lg),
          Text(title, style: AppTypography.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(body, style: AppTypography.bodyLarge.copyWith(color: AppColors.subtitle)),
          if (child != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            child!,
          ],
        ],
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep();

  @override
  Widget build(BuildContext context) {
    return _StepScaffold(
      image: Image.asset(
        'assets/images/logo.png',
        width: 120,
        height: 120,
      ),
      title: 'Welcome to Basirah',
      body: 'A quiet, private space to observe your patterns and rewire your habits over time.',
    );
  }
}

class _PhilosophyStep extends StatelessWidget {
  const _PhilosophyStep();

  @override
  Widget build(BuildContext context) {
    return const _StepScaffold(
      icon: Icons.auto_awesome_outlined,
      title: 'See. Debug. Rewire.',
      body: 'Basirah helps you see what is happening, debug repeated patterns, '
          'and rewire behavior through awareness, not pressure.',
    );
  }
}

class _PrivacyStep extends StatelessWidget {
  const _PrivacyStep();

  @override
  Widget build(BuildContext context) {
    return const _StepScaffold(
      icon: Icons.lock_outline,
      title: 'Your data stays yours',
      body: 'Everything is stored locally in an encrypted database on your device. '
          'No cloud sync, no analytics, no tracking by default.',
    );
  }
}

class _SecurityStep extends ConsumerWidget {
  const _SecurityStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final OnboardingData data = ref.watch(onboardingControllerProvider);
    return _StepScaffold(
      icon: Icons.shield_outlined,
      title: 'Add an app lock?',
      body: 'You can require biometrics or a device PIN to open Basirah. '
          'You can change this anytime in Settings.',
      child: SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        title: const Text('Enable app lock'),
        value: data.appLockEnabled,
        onChanged: (bool value) =>
            ref.read(onboardingControllerProvider.notifier).setAppLockEnabled(value),
      ),
    );
  }
}

class _EndOfDayStep extends ConsumerWidget {
  const _EndOfDayStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final OnboardingData data = ref.watch(onboardingControllerProvider);
    return _StepScaffold(
      icon: Icons.nights_stay_outlined,
      title: 'When does your day end?',
      body: 'Basirah will gently remind you to review your day at this time.',
      child: OutlinedButton.icon(
        icon: const Icon(Icons.access_time),
        label: Text(data.endOfDayTime.format(context)),
        onPressed: () async {
          final TimeOfDay? picked = await showTimePicker(
            context: context,
            initialTime: data.endOfDayTime,
          );
          if (picked != null) {
            ref.read(onboardingControllerProvider.notifier).setEndOfDayTime(picked);
          }
        },
      ),
    );
  }
}

class _BackupStep extends ConsumerWidget {
  const _BackupStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final OnboardingData data = ref.watch(onboardingControllerProvider);
    return _StepScaffold(
      icon: Icons.backup_outlined,
      title: 'Back up when you are ready',
      body: 'You can create an encrypted local backup anytime from Settings. '
          'We can also remind you occasionally.',
      child: SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        title: const Text('Remind me to back up'),
        value: data.backupReminderEnabled,
        onChanged: (bool value) =>
            ref.read(onboardingControllerProvider.notifier).setBackupReminderEnabled(value),
      ),
    );
  }
}
