/// A small colored badge showing a goal's status.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/goal.dart';

class GoalStatusBadge extends StatelessWidget {
  const GoalStatusBadge({super.key, required this.status});

  final GoalStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color) = switch (status) {
      GoalStatus.draft => ('Draft', AppColors.subtitle),
      GoalStatus.active => ('Active', AppColors.primary),
      GoalStatus.paused => ('Paused', AppColors.warning),
      GoalStatus.completed => ('Completed', AppColors.success),
      GoalStatus.failed => ('Failed', AppColors.danger),
      GoalStatus.abandoned => ('Abandoned', AppColors.subtitle),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppTypography.label.copyWith(color: color),
      ),
    );
  }
}
