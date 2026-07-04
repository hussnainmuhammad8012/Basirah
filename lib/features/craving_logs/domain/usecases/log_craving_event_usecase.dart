/// Use case: record one craving occurrence, automatically joining an
/// already-active cycle for the same catalog item or starting a new one
/// (plan section 7.8: "A cycle can be created automatically ... or
/// manually when the user notices that the same craving keeps
/// repeating").
library;

import '../../../../core/domain/urge_enums.dart';
import '../../../../core/utils/id_generator.dart';
import '../entities/craving_cycle.dart';
import '../entities/craving_event.dart';
import '../repositories/craving_logs_repository.dart';

class LogCravingEventInput {
  const LogCravingEventInput({
    this.id,
    this.catalogId,
    this.freeTextName,
    this.attachToCycle = true,
    this.explicitCycleId,
    this.cycleGroupId,
    this.dayPlanId,
    this.goalId,
    this.requirementId,
    this.causeType = CauseType.unknown,
    this.locationText,
    this.environment,
    this.peopleAroundCount,
    this.temperatureType = TemperatureType.unknown,
    this.trigger,
    this.intensityRating,
    this.outcome = UrgeOutcome.unknown,
    this.whatHappened,
    this.experience,
    this.whatHelped,
    this.whatMadeWorse,
  });

  final String? id;
  final String? catalogId;
  final String? freeTextName;
  final bool attachToCycle;
  final String? explicitCycleId;
  final String? cycleGroupId;
  final String? dayPlanId;
  final String? goalId;
  final String? requirementId;
  final CauseType causeType;
  final String? locationText;
  final String? environment;
  final int? peopleAroundCount;
  final TemperatureType temperatureType;
  final String? trigger;
  final int? intensityRating;
  final UrgeOutcome outcome;
  final String? whatHappened;
  final String? experience;
  final String? whatHelped;
  final String? whatMadeWorse;
}

class LogCravingEventUseCase {
  const LogCravingEventUseCase(this._repository);

  final CravingLogsRepository _repository;

  Future<CravingEvent> call(LogCravingEventInput input) async {
    final DateTime now = DateTime.now().toUtc();
    String? cycleId = input.explicitCycleId;

    if (cycleId == null && input.catalogId != null && input.attachToCycle) {
      final CravingCycle? activeCycle =
          await _repository.findActiveCycleForCatalog(input.catalogId!);
      if (activeCycle != null) {
        cycleId = activeCycle.id;
      } else {
        final CravingCycle newCycle = CravingCycle(
          id: IdGenerator.newId(),
          primaryCravingCatalogId: input.catalogId,
          cycleGroupId: input.cycleGroupId,
          dayPlanId: input.dayPlanId,
          goalId: input.goalId,
          requirementId: input.requirementId,
          startedAt: now,
          createdAt: now,
          updatedAt: now,
        );
        await _repository.createCravingCycle(newCycle);
        cycleId = newCycle.id;
      }
    }

    int? sequenceInCycle;
    if (cycleId != null) {
      final List<CravingEvent> existing = await _repository.getEventsForCycle(cycleId);
      sequenceInCycle = existing.length + 1;
    }

    final CravingEvent event = CravingEvent(
      id: input.id ?? IdGenerator.newId(),
      cravingCatalogId: input.catalogId,
      cravingCycleId: cycleId,
      dayPlanId: input.dayPlanId,
      goalId: input.goalId,
      requirementId: input.requirementId,
      freeTextName: input.freeTextName,
      occurredAt: now,
      sequenceInCycle: sequenceInCycle,
      causeType: input.causeType,
      locationText: input.locationText,
      environment: input.environment,
      peopleAroundCount: input.peopleAroundCount,
      temperatureType: input.temperatureType,
      trigger: input.trigger,
      intensityRating: input.intensityRating,
      outcome: input.outcome,
      whatHappened: input.whatHappened,
      experience: input.experience,
      whatHelped: input.whatHelped,
      whatMadeWorse: input.whatMadeWorse,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.addCravingEvent(event);
    return event;
  }
}
