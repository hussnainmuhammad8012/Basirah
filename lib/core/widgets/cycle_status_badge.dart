/// A small colored badge showing a craving/procrastination cycle's status.
///
/// Lives in `core/widgets` (rather than inside one feature) because
/// [CycleStatus] is a shared core enum used by both the craving logs and
/// procrastination logs features (plan sections 7.8 and 7.9).
library;

import 'package:flutter/material.dart';

import '../domain/urge_enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class CycleStatusBadge extends StatelessWidget {
  const CycleStatusBadge({super.key, required this.status});

  final CycleStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color) = switch (status) {
      CycleStatus.active => ('Active', AppColors.primary),
      CycleStatus.resolved => ('Resolved', AppColors.success),
      CycleStatus.abandoned => ('Abandoned', AppColors.subtitle),
      CycleStatus.unresolved => ('Unresolved', AppColors.warning),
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
