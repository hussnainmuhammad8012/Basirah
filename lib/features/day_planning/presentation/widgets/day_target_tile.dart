/// Displays one day target (a selected goal or requirement) with its
/// planned/actual minutes and a "Log work" action (plan section 7.6).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/duration_utils.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../goals/presentation/controllers/goals_providers.dart';
import '../../../requirements/presentation/controllers/requirements_providers.dart';
import '../../domain/entities/day_target.dart';
import 'day_target_status_badge.dart';
import 'work_entry_form_sheet.dart';

class DayTargetTile extends ConsumerWidget {
  const DayTargetTile({super.key, required this.dayPlanId, required this.target});

  final String dayPlanId;
  final DayTarget target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String title = 'Untitled target';
    if (target.goalId != null) {
      final goal = ref.watch(goalByIdProvider(target.goalId!)).value;
      title = goal?.title ?? title;
    } else if (target.requirementId != null) {
      final requirement = ref.watch(requirementByIdProvider(target.requirementId!)).value;
      title = requirement?.title ?? title;
    }

    final int planned = target.plannedMinutes ?? 0;
    final int actual = target.actualMinutes ?? 0;

    return BasirahCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(title, style: AppTypography.titleMedium)),
              DayTargetStatusBadge(status: target.status),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${DurationUtils.formatMinutes(actual)} of ${DurationUtils.formatMinutes(planned)} planned',
            style: AppTypography.subtitle,
          ),
          if (target.qualityRating != null) ...<Widget>[
            const SizedBox(height: 4),
            Text('Quality: ${target.qualityRating}/10', style: AppTypography.subtitle),
          ],
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.add, size: 16, color: AppColors.primary),
              label: const Text('Log work'),
              onPressed: () => WorkEntryFormSheet.show(context, dayPlanId: dayPlanId, target: target),
            ),
          ),
        ],
      ),
    );
  }
}
