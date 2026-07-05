/// Home screen (plan section 7.3).
///
/// The fastest entry point into the app's most important actions. The
/// 90-second timer button must always be reachable immediately after open.
/// The "Today" card and "Gentle reminder" panel are now backed by real day
/// planning data (Phase 4); craving/procrastination quick-add and metrics
/// remain placeholders until Phase 5/6.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/entrance_fade.dart';
import '../../../day_planning/domain/entities/day_plan.dart';
import '../../../day_planning/presentation/controllers/day_planning_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Basirah'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.push(RouteNames.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: <Widget>[
          EntranceFade(
            child: _UrgeTimerButton(onTap: () => context.push(RouteNames.urgeTimer)),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Today', style: AppTypography.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          const EntranceFade(
            delay: Duration(milliseconds: 40),
            child: _TodayCard(),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Quick access', style: AppTypography.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          EntranceFade(
            delay: const Duration(milliseconds: 80),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                _QuickAction(
                  icon: Icons.flag_outlined,
                  label: 'Goals',
                  onTap: () => context.push(RouteNames.goals),
                ),
                _QuickAction(
                  icon: Icons.bolt_outlined,
                  label: 'Log craving',
                  onTap: () => context.push(RouteNames.cravingLogs),
                ),
                _QuickAction(
                  icon: Icons.hourglass_bottom_outlined,
                  label: 'Log procrastination',
                  onTap: () => context.push(RouteNames.procrastinationLogs),
                ),
                _QuickAction(
                  icon: Icons.insights_outlined,
                  label: 'Metrics',
                  onTap: () => context.push(RouteNames.metrics),
                ),
                _QuickAction(
                  icon: Icons.description_outlined,
                  label: 'Reports',
                  onTap: () => context.push(RouteNames.reports),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Gentle reminder', style: AppTypography.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          const EntranceFade(
            delay: Duration(milliseconds: 120),
            child: _GentleReminderCard(),
          ),
        ],
      ),
    );
  }
}

class _TodayCard extends ConsumerWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<DayPlan?> todayAsync = ref.watch(todayDayPlanProvider);
    final bool isEodPassed = ref.watch(isEndOfDayTimePassedProvider);

    return todayAsync.when(
      loading: () => const BasirahCard(child: Text('Loading today\u2019s plan...')),
      error: (Object error, StackTrace stackTrace) => BasirahCard(child: Text('Error: $error')),
      data: (DayPlan? dayPlan) {
        if (dayPlan == null) {
          if (isEodPassed) {
            return BasirahCard(
              onTap: () async {
                final result = await ref.read(saveDaySummaryUseCaseProvider)(
                  localDate: DateTime.now(),
                  summary: '',
                );
                result.when(
                  success: (DayPlan plan) {
                    if (context.mounted) {
                      context.push(RouteNames.dayEndOfDayReviewPath(plan.id));
                    }
                  },
                  failure: (failure) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to start summary: ${failure.message}')),
                      );
                    }
                  },
                );
              },
              child: const Row(
                children: <Widget>[
                  Icon(Icons.rate_review_outlined, color: AppColors.warning),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Day summary is due', style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 2),
                        Text('No day plan was started. Tap to write today\u2019s summary.'),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppColors.subtitle),
                ],
              ),
            );
          }

          return BasirahCard(
            onTap: () => context.push(RouteNames.dayStart),
            child: const Row(
              children: <Widget>[
                Icon(Icons.today_outlined, color: AppColors.primary),
                SizedBox(width: AppSpacing.sm),
                Expanded(child: Text('No day started yet. Tap to start today\u2019s plan.')),
                Icon(Icons.chevron_right, color: AppColors.subtitle),
              ],
            ),
          );
        }

        final bool completed = dayPlan.status == DayStatus.completed;
        if (!completed && isEodPassed) {
          return BasirahCard(
            onTap: () => context.push(RouteNames.dayEndOfDayReviewPath(dayPlan.id)),
            child: const Row(
              children: <Widget>[
                Icon(Icons.nightlight_outlined, color: AppColors.warning),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('End-of-day review is due', style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height: 2),
                      Text('Your planned day is active. Tap to log actuals and summary.'),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.subtitle),
              ],
            ),
          );
        }

        return BasirahCard(
          onTap: () => context.push(RouteNames.dayDetailPath(dayPlan.id)),
          child: Row(
            children: <Widget>[
              Icon(
                completed ? Icons.check_circle_outline : Icons.today_outlined,
                color: completed ? AppColors.success : AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  completed ? 'Today\u2019s day is complete. Tap to review.' : 'Continue today\u2019s plan.',
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.subtitle),
            ],
          ),
        );
      },
    );
  }
}

class _GentleReminderCard extends ConsumerWidget {
  const _GentleReminderCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<DayPlan?> yesterdayAsync = ref.watch(yesterdayReminderProvider);

    return yesterdayAsync.when(
      loading: () => const BasirahCard(child: Text('...')),
      error: (Object error, StackTrace stackTrace) => const SizedBox.shrink(),
      data: (DayPlan? yesterday) {
        if (yesterday?.tomorrowRisk == null) {
          return const BasirahCard(
            child: Text(
              'As you use Basirah, this space will show a brief note about '
              'yesterday\u2019s pattern and one thing to watch for today.',
              style: AppTypography.subtitle,
            ),
          );
        }
        return BasirahCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(Icons.wb_twilight_outlined, color: AppColors.accent, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text('Watch for today: ${yesterday!.tomorrowRisk}'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _UrgeTimerButton extends StatelessWidget {
  const _UrgeTimerButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: AppColors.brandGradient),
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.self_improvement, color: Colors.white, size: 36),
            SizedBox(height: AppSpacing.sm),
            Text(
              'Start 90-second timer',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 4),
            Text(
              'Ride the wave. It always passes.',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      onTap: onTap,
      child: Container(
        width: 104,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Column(
          children: <Widget>[
            Icon(icon, color: AppColors.primary),
            const SizedBox(height: AppSpacing.xs),
            Text(label, textAlign: TextAlign.center, style: AppTypography.subtitle),
          ],
        ),
      ),
    );
  }
}
