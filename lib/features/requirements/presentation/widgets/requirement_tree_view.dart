/// Displays a goal's requirements as a collapsible tree (plan section 7.5,
/// "Nested requirements": database supports unlimited nesting, UI displays
/// a collapsible tree).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/entities/requirement.dart';
import '../controllers/requirements_providers.dart';
import 'requirement_status_badge.dart';

class RequirementTreeView extends ConsumerWidget {
  const RequirementTreeView({super.key, required this.goalId});

  final String goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Requirement>> allAsync = ref.watch(requirementsForGoalProvider(goalId));

    return allAsync.when(
      loading: () => const LoadingView(),
      error: (Object error, StackTrace stackTrace) => Text('Error: $error'),
      data: (List<Requirement> all) {
        final List<Requirement> topLevel =
            all.where((Requirement r) => r.parentRequirementId == null).toList()
              ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

        if (topLevel.isEmpty) {
          return EmptyState(
            icon: Icons.account_tree_outlined,
            title: 'No requirements yet',
            message: 'Break this goal into requirements to track progress in detail.',
            actionLabel: 'Add requirement',
            onAction: () => context.push(RouteNames.createRequirementPath(goalId)),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: topLevel
              .map((Requirement r) => RequirementTreeNode(requirement: r, depth: 0))
              .toList(),
        );
      },
    );
  }
}

class RequirementTreeNode extends ConsumerWidget {
  const RequirementTreeNode({super.key, required this.requirement, this.depth = 0});

  final Requirement requirement;
  final int depth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Requirement>> childrenAsync =
        ref.watch(childRequirementsProvider(requirement.id));

    final List<Requirement> children = childrenAsync.maybeWhen(
      data: (List<Requirement> data) => data..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
      orElse: () => const <Requirement>[],
    );

    return Padding(
      padding: EdgeInsets.only(left: depth * AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            onTap: () => context.push(RouteNames.requirementDetailPath(requirement.id)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.subdirectory_arrow_right, size: 16, color: AppColors.subtitle),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(requirement.title, style: AppTypography.bodyLarge),
                  ),
                  RequirementStatusBadge(status: requirement.status),
                ],
              ),
            ),
          ),
          if (children.isNotEmpty)
            ...children.map(
              (Requirement child) => RequirementTreeNode(requirement: child, depth: depth + 1),
            ),
        ],
      ),
    );
  }
}
