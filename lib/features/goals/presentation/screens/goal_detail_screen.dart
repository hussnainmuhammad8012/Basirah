/// Goal detail screen (plan section 7.4): shows goal info, transparent
/// progress estimate, and the requirement tree.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/basirah_rich_text_editor.dart';
import '../../../rich_notes/presentation/widgets/attachments_gallery.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../requirements/domain/entities/requirement.dart';
import '../../../requirements/presentation/controllers/requirements_providers.dart';
import '../../../requirements/presentation/widgets/requirement_tree_view.dart';
import '../../domain/entities/goal.dart';
import '../../domain/usecases/calculate_goal_progress_usecase.dart';
import '../controllers/goals_providers.dart';
import '../widgets/goal_status_badge.dart';

class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.goalId});

  final String goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Goal?> goalAsync = ref.watch(goalByIdProvider(goalId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Goal'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit goal',
            onPressed: () => context.push(RouteNames.editGoalPath(goalId)),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Requirement'),
        onPressed: () => context.push(RouteNames.createRequirementPath(goalId)),
      ),
      body: goalAsync.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
        data: (Goal? goal) {
          if (goal == null) {
            return const Center(child: Text('This goal was not found.'));
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: Text(goal.title, style: AppTypography.headlineMedium)),
                  GoalStatusBadge(status: goal.status),
                ],
              ),
              if (goal.description != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                BasirahRichTextDisplay(jsonString: goal.description),
              ],
              const SizedBox(height: AppSpacing.lg),
              _GoalProgressCard(goal: goal),
              const SizedBox(height: AppSpacing.lg),
              if (goal.why != null) _InfoSection(title: 'Why this goal', body: goal.why!),
              if (goal.fulfillmentPlan != null)
                _InfoSection(title: 'Fulfillment plan', body: goal.fulfillmentPlan!),
              const SizedBox(height: AppSpacing.md),
              AttachmentsGallery(ownerType: 'goal', ownerId: goal.id),
              const SizedBox(height: AppSpacing.lg),
              const Text('Requirements', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              RequirementTreeView(goalId: goalId),
              const SizedBox(height: AppSpacing.xxl),
            ],
          );
        },
      ),
    );
  }
}

class _GoalProgressCard extends ConsumerWidget {
  const _GoalProgressCard({required this.goal});

  final Goal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Requirement>> requirementsAsync =
        ref.watch(requirementsForGoalProvider(goal.id));

    return requirementsAsync.when(
      loading: () => const LoadingView(),
      error: (Object error, StackTrace stackTrace) => const SizedBox.shrink(),
      data: (List<Requirement> requirements) {
        final GoalProgressSnapshot snapshot = ref.read(calculateGoalProgressUseCaseProvider).call(
              goal: goal,
              requirements: requirements,
            );

        return BasirahCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Text('Progress', style: AppTypography.titleMedium),
                  const Spacer(),
                  Text(
                    '${snapshot.completionPercent.round()}%',
                    style: AppTypography.titleMedium.copyWith(color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: LinearProgressIndicator(
                  value: (snapshot.completionPercent / 100).clamp(0, 1),
                  minHeight: 8,
                  backgroundColor: AppColors.border,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${snapshot.completedRequirements} of ${snapshot.totalRequirements} requirements completed',
                style: AppTypography.subtitle,
              ),
              const SizedBox(height: 4),
              Text(
                _likelihoodLabel(snapshot.likelihood),
                style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
      },
    );
  }

  String _likelihoodLabel(GoalLikelihoodLabel label) {
    return switch (label) {
      GoalLikelihoodLabel.onTrack => 'On track',
      GoalLikelihoodLabel.slightlyAtRisk => 'Slightly at risk',
      GoalLikelihoodLabel.highRisk => 'High risk',
      GoalLikelihoodLabel.needsReplanning => 'Needs replanning',
      GoalLikelihoodLabel.notEnoughData => 'Not enough data yet',
    };
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: AppTypography.titleMedium),
          const SizedBox(height: 4),
          BasirahRichTextDisplay(jsonString: body),
        ],
      ),
    );
  }
}
