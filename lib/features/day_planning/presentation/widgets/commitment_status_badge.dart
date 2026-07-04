/// A small colored badge showing a day commitment's status.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/day_commitment.dart';

class CommitmentStatusBadge extends StatelessWidget {
  const CommitmentStatusBadge({super.key, required this.status});

  final CommitmentStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color) = switch (status) {
      CommitmentStatus.pending => ('Pending', AppColors.subtitle),
      CommitmentStatus.done => ('Done', AppColors.success),
      CommitmentStatus.partial => ('Partial', AppColors.warning),
      CommitmentStatus.missed => ('Missed', AppColors.danger),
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
