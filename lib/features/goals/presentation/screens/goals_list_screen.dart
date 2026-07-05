/// Goals list screen (plan section 7.4).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/delta_text_codec.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/entrance_fade.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/entities/goal.dart';
import '../controllers/goals_providers.dart';
import '../widgets/goal_status_badge.dart';

class GoalsListScreen extends ConsumerWidget {
  const GoalsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Goal>> goalsAsync = ref.watch(allGoalsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Goals')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(RouteNames.createGoal),
        tooltip: 'Add goal',
        child: const Icon(Icons.add),
      ),
      body: goalsAsync.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
        data: (List<Goal> goals) {
          if (goals.isEmpty) {
            return EmptyState(
              icon: Icons.flag_outlined,
              title: 'No goals yet',
              message: 'Create your first goal to start structuring your work.',
              actionLabel: 'Create goal',
              onAction: () => context.push(RouteNames.createGoal),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: goals.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) {
              final Goal goal = goals[index];
              return EntranceFade(
                delay: Duration(milliseconds: 30 * index.clamp(0, 6)),
                child: BasirahCard(
                  onTap: () => context.push(RouteNames.goalDetailPath(goal.id)),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(goal.title, style: AppTypography.titleMedium),
                            if (goal.description != null) ...<Widget>[
                              () {
                                final String? plainText = DeltaTextCodec.decodeToPlainText(goal.description);
                                if (plainText == null || plainText.trim().isEmpty) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    plainText,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.subtitle,
                                  ),
                                );
                              }(),
                            ],
                            const SizedBox(height: AppSpacing.sm),
                            GoalStatusBadge(status: goal.status),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
