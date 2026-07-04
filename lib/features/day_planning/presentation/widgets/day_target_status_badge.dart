/// A small colored badge showing a day target's status.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/day_target.dart';

class DayTargetStatusBadge extends StatelessWidget {
  const DayTargetStatusBadge({super.key, required this.status});

  final DayTargetStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color) = switch (status) {
      DayTargetStatus.pending => ('Pending', AppColors.subtitle),
      DayTargetStatus.inProgress => ('In progress', AppColors.primary),
      DayTargetStatus.done => ('Done', AppColors.success),
      DayTargetStatus.skipped => ('Skipped', AppColors.subtitle),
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
