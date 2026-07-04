/// Maps between the `craving_cycles` Drift row and the [CravingCycle]
/// domain entity.
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/urge_tables.dart';
import '../../../../core/domain/urge_enums.dart';
import '../../../../core/utils/delta_text_codec.dart';
import '../../domain/entities/craving_cycle.dart';

abstract final class CravingCycleMapper {
  static CravingCycle fromRow(CravingCycleRow row) {
    return CravingCycle(
      id: row.id,
      title: row.title,
      primaryCravingCatalogId: row.primaryCravingCatalogId,
      cycleGroupId: row.cycleGroupId,
      dayPlanId: row.dayPlanId,
      goalId: row.goalId,
      requirementId: row.requirementId,
      startedAt: row.startedAt,
      endedAt: row.endedAt,
      status: _parseStatus(row.status),
      mainTrigger: DeltaTextCodec.decodeToPlainText(row.mainTriggerDeltaJson),
      finalOutcome: _parseOutcome(row.finalOutcome),
      reflection: DeltaTextCodec.decodeToPlainText(row.reflectionDeltaJson),
      whatStoppedIt: DeltaTextCodec.decodeToPlainText(row.whatStoppedItDeltaJson),
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static CravingCyclesCompanion toCompanion(CravingCycle cycle) {
    return CravingCyclesCompanion(
      id: Value<String>(cycle.id),
      title: Value<String?>(cycle.title),
      primaryCravingCatalogId: Value<String?>(cycle.primaryCravingCatalogId),
      cycleGroupId: Value<String?>(cycle.cycleGroupId),
      dayPlanId: Value<String?>(cycle.dayPlanId),
      goalId: Value<String?>(cycle.goalId),
      requirementId: Value<String?>(cycle.requirementId),
      startedAt: Value<DateTime>(cycle.startedAt),
      endedAt: Value<DateTime?>(cycle.endedAt),
      status: Value<String>(_statusToString(cycle.status)),
      mainTriggerDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(cycle.mainTrigger)),
      finalOutcome: Value<String?>(
        cycle.finalOutcome == null ? null : _outcomeToString(cycle.finalOutcome!),
      ),
      reflectionDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(cycle.reflection)),
      whatStoppedItDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(cycle.whatStoppedIt)),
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

  static UrgeOutcome? _parseOutcome(String? value) {
    switch (value) {
      case UrgeOutcomeValues.survived:
        return UrgeOutcome.survived;
      case UrgeOutcomeValues.failed:
        return UrgeOutcome.failed;
      case UrgeOutcomeValues.grey:
        return UrgeOutcome.grey;
      case UrgeOutcomeValues.unknown:
        return UrgeOutcome.unknown;
      default:
        return null;
    }
  }

  static String _outcomeToString(UrgeOutcome outcome) {
    switch (outcome) {
      case UrgeOutcome.survived:
        return UrgeOutcomeValues.survived;
      case UrgeOutcome.failed:
        return UrgeOutcomeValues.failed;
      case UrgeOutcome.grey:
        return UrgeOutcomeValues.grey;
      case UrgeOutcome.unknown:
        return UrgeOutcomeValues.unknown;
    }
  }
}
