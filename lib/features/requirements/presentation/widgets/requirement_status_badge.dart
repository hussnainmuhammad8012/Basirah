/// A small colored badge showing a requirement's status.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/requirement.dart';

class RequirementStatusBadge extends StatelessWidget {
  const RequirementStatusBadge({super.key, required this.status});

  final RequirementStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color) = switch (status) {
      RequirementStatus.notStarted => ('Not started', AppColors.subtitle),
      RequirementStatus.active => ('Active', AppColors.primary),
      RequirementStatus.blocked => ('Blocked', AppColors.warning),
      RequirementStatus.completed => ('Completed', AppColors.success),
      RequirementStatus.completedLate => ('Completed late', AppColors.success),
      RequirementStatus.skipped => ('Skipped', AppColors.subtitle),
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
