/// Day detail screen: shows the active/completed day's commitments,
/// targets, and a shortcut into the end-of-day review (plan section 7.6).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/entities/day_commitment.dart';
import '../../domain/entities/day_plan.dart';
import '../../domain/entities/day_target.dart';
import '../controllers/day_planning_providers.dart';
import '../widgets/commitment_status_badge.dart';
import '../widgets/day_target_tile.dart';

class DayDetailScreen extends ConsumerWidget {
  const DayDetailScreen({super.key, required this.dayId});

  final String dayId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<DayPlan?> dayPlanAsync = ref.watch(dayPlanByIdProvider(dayId));

    return Scaffold(
      appBar: AppBar(title: const Text('Today\u2019s plan')),
      body: dayPlanAsync.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
        data: (DayPlan? dayPlan) {
          if (dayPlan == null) {
            return const Center(child: Text('This day plan was not found.'));
          }

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(_dayTypeLabel(dayPlan.dayType), style: AppTypography.headlineMedium),
                  ),
                  _DayStatusBadge(status: dayPlan.status),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const Text('Must-do commitments', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              _CommitmentsList(dayPlanId: dayId),
              const SizedBox(height: AppSpacing.lg),
              const Text('Targets', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              _TargetsList(dayPlanId: dayId),
              const SizedBox(height: AppSpacing.xl),
              if (dayPlan.status != DayStatus.completed)
                BasirahPrimaryButton(
                  label: 'End day / Review',
                  icon: Icons.nightlight_outlined,
                  onPressed: () => context.push(RouteNames.dayEndOfDayReviewPath(dayId)),
                )
              else if (dayPlan.reflection != null) ...<Widget>[
                const Text('Reflection', style: AppTypography.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                BasirahCard(child: Text(dayPlan.reflection!)),
              ],
            ],
          );
        },
      ),
    );
  }

  String _dayTypeLabel(DayType type) => switch (type) {
        DayType.singleGoal => 'Single goal day',
        DayType.multiGoal => 'Multi goal day',
        DayType.singleRequirement => 'Single requirement day',
        DayType.multiRequirement => 'Multi requirement day',
      };
}

class _DayStatusBadge extends StatelessWidget {
  const _DayStatusBadge({required this.status});

  final DayStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color) = switch (status) {
      DayStatus.planned => ('Planned', AppColors.subtitle),
      DayStatus.active => ('Active', AppColors.primary),
      DayStatus.reviewDue => ('Review due', AppColors.warning),
      DayStatus.completed => ('Completed', AppColors.success),
      DayStatus.missed => ('Missed', AppColors.danger),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: AppTypography.label.copyWith(color: color)),
    );
  }
}

class _CommitmentsList extends ConsumerWidget {
  const _CommitmentsList({required this.dayPlanId});

  final String dayPlanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<DayCommitment>> commitmentsAsync =
        ref.watch(commitmentsForDayProvider(dayPlanId));

    return commitmentsAsync.when(
      loading: () => const LoadingView(),
      error: (Object error, StackTrace stackTrace) => Text('Error: $error'),
      data: (List<DayCommitment> commitments) {
        if (commitments.isEmpty) {
          return const EmptyState(icon: Icons.flag_outlined, title: 'No commitments set');
        }
        return Column(
          children: commitments
              .map((DayCommitment c) => BasirahCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(child: Text(c.title)),
                        CommitmentStatusBadge(status: c.status),
                      ],
                    ),
                  ))
              .toList()
              .expand((Widget w) => <Widget>[w, const SizedBox(height: AppSpacing.sm)])
              .toList(),
        );
      },
    );
  }
}

class _TargetsList extends ConsumerWidget {
  const _TargetsList({required this.dayPlanId});

  final String dayPlanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<DayTarget>> targetsAsync = ref.watch(targetsForDayProvider(dayPlanId));

    return targetsAsync.when(
      loading: () => const LoadingView(),
      error: (Object error, StackTrace stackTrace) => Text('Error: $error'),
      data: (List<DayTarget> targets) {
        if (targets.isEmpty) {
          return const EmptyState(icon: Icons.track_changes_outlined, title: 'No targets set');
        }
        return Column(
          children: targets
              .map((DayTarget t) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: DayTargetTile(dayPlanId: dayPlanId, target: t),
                  ))
              .toList(),
        );
      },
    );
  }
}
