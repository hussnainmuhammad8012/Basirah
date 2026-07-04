/// Maps between the `procrastination_cycles` Drift row and the
/// [ProcrastinationCycle] domain entity.
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/urge_tables.dart';
import '../../../../core/domain/urge_enums.dart';
import '../../../../core/utils/delta_text_codec.dart';
import '../../domain/entities/procrastination_cycle.dart';

abstract final class ProcrastinationCycleMapper {
  static ProcrastinationCycle fromRow(ProcrastinationCycleRow row) {
    return ProcrastinationCycle(
      id: row.id,
      title: row.title,
      primaryProcrastinationCatalogId: row.primaryProcrastinationCatalogId,
      cycleGroupId: row.cycleGroupId,
      dayPlanId: row.dayPlanId,
      goalId: row.goalId,
      requirementId: row.requirementId,
      startedAt: row.startedAt,
      endedAt: row.endedAt,
      status: _parseStatus(row.status),
      mainDelayedPart: DeltaTextCodec.decodeToPlainText(row.mainDelayedPartDeltaJson),
      mainRepeatReason: DeltaTextCodec.decodeToPlainText(row.mainRepeatReasonDeltaJson),
      finalOutcome: _parseOutcome(row.finalOutcome),
      whatBrokeCycle: DeltaTextCodec.decodeToPlainText(row.whatBrokeCycleDeltaJson),
      reflection: DeltaTextCodec.decodeToPlainText(row.reflectionDeltaJson),
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static ProcrastinationCyclesCompanion toCompanion(ProcrastinationCycle cycle) {
    return ProcrastinationCyclesCompanion(
      id: Value<String>(cycle.id),
      title: Value<String?>(cycle.title),
      primaryProcrastinationCatalogId: Value<String?>(cycle.primaryProcrastinationCatalogId),
      cycleGroupId: Value<String?>(cycle.cycleGroupId),
      dayPlanId: Value<String?>(cycle.dayPlanId),
      goalId: Value<String?>(cycle.goalId),
      requirementId: Value<String?>(cycle.requirementId),
      startedAt: Value<DateTime>(cycle.startedAt),
      endedAt: Value<DateTime?>(cycle.endedAt),
      status: Value<String>(_statusToString(cycle.status)),
      mainDelayedPartDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(cycle.mainDelayedPart)),
      mainRepeatReasonDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(cycle.mainRepeatReason)),
      finalOutcome: Value<String?>(
        cycle.finalOutcome == null ? null : _outcomeToString(cycle.finalOutcome!),
      ),
      whatBrokeCycleDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(cycle.whatBrokeCycle)),
      reflectionDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(cycle.reflection)),
      createdAt: Value<DateTime>(cycle.createdAt),
      updatedAt: Value<DateTime>(cycle.updatedAt),
    );
  }

  static CycleStatus _parseStatus(String value) {
    switch (value) {
      case CycleStatusValues.resolved:
        return CycleStatus.resolved;
      case CycleStatusValues.abandoned:
        return CycleStatus.abandoned;
      case CycleStatusValues.unresolved:
        return CycleStatus.unresolved;
      default:
        return CycleStatus.active;
    }
  }

  static String _statusToString(CycleStatus status) {
    switch (status) {
      case CycleStatus.active:
        return CycleStatusValues.active;
      case CycleStatus.resolved:
        return CycleStatusValues.resolved;
      case CycleStatus.abandoned:
        return CycleStatusValues.abandoned;
      case CycleStatus.unresolved:
        return CycleStatusValues.unresolved;
    }
  }

  static ProcrastinationOutcome? _parseOutcome(String? value) {
    switch (value) {
      case ProcrastinationOutcomeValues.returnedToWork:
        return ProcrastinationOutcome.returnedToWork;
      case ProcrastinationOutcomeValues.delayedButCompleted:
        return ProcrastinationOutcome.delayedButCompleted;
      case ProcrastinationOutcomeValues.lostSession:
        return ProcrastinationOutcome.lostSession;
      case ProcrastinationOutcomeValues.unresolved:
        return ProcrastinationOutcome.unresolved;
      default:
        return null;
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
