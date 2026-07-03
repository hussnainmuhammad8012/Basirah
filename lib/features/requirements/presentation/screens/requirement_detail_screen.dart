/// Requirement detail screen (plan section 7.5).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/entities/requirement.dart';
import '../controllers/requirements_providers.dart';
import '../widgets/requirement_status_badge.dart';
import '../widgets/requirement_tree_view.dart';

class RequirementDetailScreen extends ConsumerWidget {
  const RequirementDetailScreen({super.key, required this.requirementId});

  final String requirementId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Requirement?> requirementAsync =
        ref.watch(requirementByIdProvider(requirementId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Requirement'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              final Requirement? requirement = requirementAsync.value;
              context.push(
                RouteNames.editRequirementPath(requirementId, goalId: requirement?.goalId),
              );
            },
          ),
        ],
      ),
      floatingActionButton: requirementAsync.maybeWhen(
        data: (Requirement? requirement) => requirement == null
            ? null
            : FloatingActionButton.extended(
                icon: const Icon(Icons.add),
                label: const Text('Sub-requirement'),
                onPressed: () => context.push(
                  '${RouteNames.createRequirementPath(requirement.goalId ?? '')}'
                  '?parentRequirementId=$requirementId',
                ),
              ),
        orElse: () => null,
      ),
      body: requirementAsync.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
        data: (Requirement? requirement) {
          if (requirement == null) {
            return const Center(child: Text('This requirement was not found.'));
          }

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(requirement.title, style: AppTypography.headlineMedium),
                  ),
                  RequirementStatusBadge(status: requirement.status),
                ],
              ),
              if (requirement.description != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(requirement.description!, style: AppTypography.bodyMedium),
              ],
              if (requirement.whyFits != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                const Text('Why this fits', style: AppTypography.titleMedium),
                const SizedBox(height: 4),
                Text(requirement.whyFits!, style: AppTypography.bodyMedium),
              ],
              if (requirement.importanceRating != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Importance: ${requirement.importanceRating}/10',
                  style: AppTypography.subtitle,
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              const Text('Sub-requirements', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              _ChildRequirements(parentRequirementId: requirementId),
            ],
          );
        },
      ),
    );
  }
}

class _ChildRequirements extends ConsumerWidget {
  const _ChildRequirements({required this.parentRequirementId});

  final String parentRequirementId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Requirement>> childrenAsync =
        ref.watch(childRequirementsProvider(parentRequirementId));

    return childrenAsync.when(
      loading: () => const LoadingView(),
      error: (Object error, StackTrace stackTrace) => Text('Error: $error'),
      data: (List<Requirement> children) {
        if (children.isEmpty) {
          return const EmptyState(
            icon: Icons.account_tree_outlined,
            title: 'No sub-requirements yet',
          );
        }
        return Column(
          children: children
              .map((Requirement r) => RequirementTreeNode(requirement: r))
              .toList(),
        );
      },
    );
  }
}
