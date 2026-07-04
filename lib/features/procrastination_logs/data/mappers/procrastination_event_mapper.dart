/// Maps between the `procrastination_events` Drift row and the
/// [ProcrastinationEvent] domain entity.
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/urge_tables.dart';
import '../../../../core/domain/urge_enums.dart';
import '../../../../core/utils/delta_text_codec.dart';
import '../../domain/entities/procrastination_event.dart';

abstract final class ProcrastinationEventMapper {
  static ProcrastinationEvent fromRow(ProcrastinationEventRow row) {
    return ProcrastinationEvent(
      id: row.id,
      procrastinationCatalogId: row.procrastinationCatalogId,
      procrastinationCycleId: row.procrastinationCycleId,
      dayPlanId: row.dayPlanId,
      goalId: row.goalId,
      requirementId: row.requirementId,
      startedAt: row.startedAt,
      sequenceInCycle: row.sequenceInCycle,
      endedAt: row.endedAt,
      durationMinutes: row.durationMinutes,
      requirementPart: DeltaTextCodec.decodeToPlainText(row.requirementPartDeltaJson),
      whyThisPartCausedDelay:
          DeltaTextCodec.decodeToPlainText(row.whyThisPartCausedDelayDeltaJson),
      emotionalState: row.emotionalState,
      difficultyRating: row.difficultyRating,
      clarityRating: row.clarityRating,
      energyRating: row.energyRating,
      whatFixedIt: DeltaTextCodec.decodeToPlainText(row.whatFixedItDeltaJson),
      howReturned: DeltaTextCodec.decodeToPlainText(row.howReturnedDeltaJson),
      outcome: _parseOutcome(row.outcome),
      note: DeltaTextCodec.decodeToPlainText(row.noteDeltaJson),
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static ProcrastinationEventsCompanion toCompanion(ProcrastinationEvent event) {
    return ProcrastinationEventsCompanion(
      id: Value<String>(event.id),
      procrastinationCatalogId: Value<String?>(event.procrastinationCatalogId),
      procrastinationCycleId: Value<String?>(event.procrastinationCycleId),
      dayPlanId: Value<String?>(event.dayPlanId),
      goalId: Value<String?>(event.goalId),
      requirementId: Value<String?>(event.requirementId),
      startedAt: Value<DateTime>(event.startedAt),
      sequenceInCycle: Value<int?>(event.sequenceInCycle),
      endedAt: Value<DateTime?>(event.endedAt),
      durationMinutes: Value<int?>(event.durationMinutes),
      requirementPartDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(event.requirementPart)),
      whyThisPartCausedDelayDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(event.whyThisPartCausedDelay)),
      emotionalState: Value<String?>(event.emotionalState),
      difficultyRating: Value<int?>(event.difficultyRating),
      clarityRating: Value<int?>(event.clarityRating),
      energyRating: Value<int?>(event.energyRating),
      whatFixedItDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(event.whatFixedIt)),
      howReturnedDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(event.howReturned)),
      outcome: Value<String>(_outcomeToString(event.outcome)),
      noteDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(event.note)),
      createdAt: Value<DateTime>(event.createdAt),
      updatedAt: Value<DateTime>(event.updatedAt),
    );
  }

  static ProcrastinationOutcome _parseOutcome(String value) {
    switch (value) {
      case ProcrastinationOutcomeValues.returnedToWork:
        return ProcrastinationOutcome.returnedToWork;
      case ProcrastinationOutcomeValues.delayedButCompleted:
        return ProcrastinationOutcome.delayedButCompleted;
      case ProcrastinationOutcomeValues.lostSession:
        return ProcrastinationOutcome.lostSession;
      default:
        return ProcrastinationOutcome.unresolved;
    }
  }

  static String _outcomeToString(ProcrastinationOutcome outcome) {
    switch (outcome) {
      case ProcrastinationOutcome.returnedToWork:
        return ProcrastinationOutcomeValues.returnedToWork;
      case ProcrastinationOutcome.delayedButCompleted:
        return ProcrastinationOutcomeValues.delayedButCompleted;
      case ProcrastinationOutcome.lostSession:
        return ProcrastinationOutcomeValues.lostSession;
      case ProcrastinationOutcome.unresolved:
        return ProcrastinationOutcomeValues.unresolved;
    }
  }
}
