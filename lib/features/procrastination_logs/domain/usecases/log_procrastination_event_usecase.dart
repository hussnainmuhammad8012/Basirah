/// Use case: record one procrastination/avoidance episode, automatically
/// joining an already-active cycle for the same goal/requirement or
/// starting a new one (plan section 7.9: "A cycle can be created
/// automatically when multiple procrastination events are logged close
/// together for the same goal/requirement, or manually by the user").
library;

import '../../../../core/domain/urge_enums.dart';
import '../../../../core/utils/id_generator.dart';
import '../entities/procrastination_cycle.dart';
import '../entities/procrastination_event.dart';
import '../repositories/procrastination_logs_repository.dart';

class LogProcrastinationEventInput {
  const LogProcrastinationEventInput({
    this.id,
    this.catalogId,
    this.attachToCycle = true,
    this.explicitCycleId,
    this.cycleGroupId,
    this.dayPlanId,
    this.goalId,
    this.requirementId,
    this.endedAt,
    this.durationMinutes,
    this.requirementPart,
    this.whyThisPartCausedDelay,
    this.emotionalState,
    this.difficultyRating,
    this.clarityRating,
    this.energyRating,
    this.whatFixedIt,
    this.howReturned,
    this.outcome = ProcrastinationOutcome.unresolved,
    this.note,
  });

  final String? id;
  final String? catalogId;
  final bool attachToCycle;
  final String? explicitCycleId;
  final String? cycleGroupId;
  final String? dayPlanId;
  final String? goalId;
  final String? requirementId;
  final DateTime? endedAt;
  final int? durationMinutes;
  final String? requirementPart;
  final String? whyThisPartCausedDelay;
  final String? emotionalState;
  final int? difficultyRating;
  final int? clarityRating;
  final int? energyRating;
  final String? whatFixedIt;
  final String? howReturned;
  final ProcrastinationOutcome outcome;
  final String? note;
}

class LogProcrastinationEventUseCase {
  const LogProcrastinationEventUseCase(this._repository);

  final ProcrastinationLogsRepository _repository;

  Future<ProcrastinationEvent> call(LogProcrastinationEventInput input) async {
    final DateTime now = DateTime.now().toUtc();
    String? cycleId = input.explicitCycleId;

    if (cycleId == null && input.attachToCycle && (input.goalId != null || input.requirementId != null)) {
      final ProcrastinationCycle? activeCycle = await _repository.findActiveCycleForOwner(
        goalId: input.goalId,
        requirementId: input.requirementId,
      );
      if (activeCycle != null) {
        cycleId = activeCycle.id;
      } else {
        final ProcrastinationCycle newCycle = ProcrastinationCycle(
          id: IdGenerator.newId(),
          primaryProcrastinationCatalogId: input.catalogId,
          cycleGroupId: input.cycleGroupId,
          dayPlanId: input.dayPlanId,
          goalId: input.goalId,
          requirementId: input.requirementId,
          startedAt: now,
          createdAt: now,
          updatedAt: now,
        );
        await _repository.createProcrastinationCycle(newCycle);
        cycleId = newCycle.id;
      }
    }

    int? sequenceInCycle;
    if (cycleId != null) {
      final List<ProcrastinationEvent> existing = await _repository.getEventsForCycle(cycleId);
      sequenceInCycle = existing.length + 1;
    }

    final ProcrastinationEvent event = ProcrastinationEvent(
      id: input.id ?? IdGenerator.newId(),
      procrastinationCatalogId: input.catalogId,
      procrastinationCycleId: cycleId,
      dayPlanId: input.dayPlanId,
      goalId: input.goalId,
      requirementId: input.requirementId,
      startedAt: now,
      sequenceInCycle: sequenceInCycle,
      endedAt: input.endedAt,
      durationMinutes: input.durationMinutes,
      requirementPart: input.requirementPart,
      whyThisPartCausedDelay: input.whyThisPartCausedDelay,
      emotionalState: input.emotionalState,
      difficultyRating: input.difficultyRating,
      clarityRating: input.clarityRating,
      energyRating: input.energyRating,
      whatFixedIt: input.whatFixedIt,
      howReturned: input.howReturned,
      outcome: input.outcome,
      note: input.note,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.addProcrastinationEvent(event);
    return event;
  }
}
