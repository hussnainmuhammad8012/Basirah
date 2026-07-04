/// Domain entity for a procrastination cycle: a repeated avoidance loop
/// around a goal, requirement, or requirement part (plan section 7.9,
/// "Procrastination cycle fields").
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/domain/urge_enums.dart';

part 'procrastination_cycle.freezed.dart';

@freezed
abstract class ProcrastinationCycle with _$ProcrastinationCycle {
  const factory ProcrastinationCycle({
    required String id,
    String? title,
    String? primaryProcrastinationCatalogId,
    String? cycleGroupId,
    String? dayPlanId,
    String? goalId,
    String? requirementId,
    required DateTime startedAt,
    DateTime? endedAt,
    @Default(CycleStatus.active) CycleStatus status,
    String? mainDelayedPart,
    String? mainRepeatReason,
    ProcrastinationOutcome? finalOutcome,
    String? whatBrokeCycle,
    String? reflection,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ProcrastinationCycle;
}
