/// Domain entity for one specific procrastination/avoidance episode,
/// inside or outside a cycle (plan section 7.9, "Procrastination event
/// fields").
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/domain/urge_enums.dart';

part 'procrastination_event.freezed.dart';

@freezed
abstract class ProcrastinationEvent with _$ProcrastinationEvent {
  const factory ProcrastinationEvent({
    required String id,
    String? procrastinationCatalogId,
    String? procrastinationCycleId,
    String? dayPlanId,
    String? goalId,
    String? requirementId,
    required DateTime startedAt,
    int? sequenceInCycle,
    DateTime? endedAt,
    int? durationMinutes,
    String? requirementPart,
    String? whyThisPartCausedDelay,
    String? emotionalState,
    int? difficultyRating,
    int? clarityRating,
    int? energyRating,
    String? whatFixedIt,
    String? howReturned,
    @Default(ProcrastinationOutcome.unresolved) ProcrastinationOutcome outcome,
    String? note,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ProcrastinationEvent;
}
