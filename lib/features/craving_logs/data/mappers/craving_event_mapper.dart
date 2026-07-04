/// Maps between the `craving_events` Drift row and the [CravingEvent]
/// domain entity.
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/urge_tables.dart';
import '../../../../core/domain/urge_enums.dart';
import '../../../../core/utils/delta_text_codec.dart';
import '../../domain/entities/craving_event.dart';

abstract final class CravingEventMapper {
  static CravingEvent fromRow(CravingEventRow row) {
    return CravingEvent(
      id: row.id,
      cravingCatalogId: row.cravingCatalogId,
      cravingCycleId: row.cravingCycleId,
      dayPlanId: row.dayPlanId,
      goalId: row.goalId,
      requirementId: row.requirementId,
      freeTextName: row.freeTextName,
      occurredAt: row.occurredAt,
      sequenceInCycle: row.sequenceInCycle,
      causeType: _parseCauseType(row.causeType),
      locationText: row.locationText,
      environment: DeltaTextCodec.decodeToPlainText(row.environmentDeltaJson),
      peopleAroundCount: row.peopleAroundCount,
      temperatureType: _parseTemperatureType(row.temperatureType),
      trigger: DeltaTextCodec.decodeToPlainText(row.triggerDeltaJson),
      intensityRating: row.intensityRating,
      outcome: _parseOutcome(row.outcome),
      whatHappened: DeltaTextCodec.decodeToPlainText(row.whatHappenedDeltaJson),
      experience: DeltaTextCodec.decodeToPlainText(row.experienceDeltaJson),
      whatHelped: DeltaTextCodec.decodeToPlainText(row.whatHelpedDeltaJson),
      whatMadeWorse: DeltaTextCodec.decodeToPlainText(row.whatMadeWorseDeltaJson),
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static CravingEventsCompanion toCompanion(CravingEvent event) {
    return CravingEventsCompanion(
      id: Value<String>(event.id),
      cravingCatalogId: Value<String?>(event.cravingCatalogId),
      cravingCycleId: Value<String?>(event.cravingCycleId),
      dayPlanId: Value<String?>(event.dayPlanId),
      goalId: Value<String?>(event.goalId),
      requirementId: Value<String?>(event.requirementId),
      freeTextName: Value<String?>(event.freeTextName),
      occurredAt: Value<DateTime>(event.occurredAt),
      sequenceInCycle: Value<int?>(event.sequenceInCycle),
      causeType: Value<String>(_causeTypeToString(event.causeType)),
      locationText: Value<String?>(event.locationText),
      environmentDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(event.environment)),
      peopleAroundCount: Value<int?>(event.peopleAroundCount),
      temperatureType: Value<String>(_temperatureTypeToString(event.temperatureType)),
      triggerDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(event.trigger)),
      intensityRating: Value<int?>(event.intensityRating),
      outcome: Value<String>(_outcomeToString(event.outcome)),
      whatHappenedDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(event.whatHappened)),
      experienceDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(event.experience)),
      whatHelpedDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(event.whatHelped)),
      whatMadeWorseDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(event.whatMadeWorse)),
      createdAt: Value<DateTime>(event.createdAt),
      updatedAt: Value<DateTime>(event.updatedAt),
    );
  }

  static CauseType _parseCauseType(String value) {
    switch (value) {
      case CauseTypeValues.internal:
        return CauseType.internal;
      case CauseTypeValues.external:
        return CauseType.external;
      case CauseTypeValues.mixed:
        return CauseType.mixed;
      default:
        return CauseType.unknown;
    }
  }

  static String _causeTypeToString(CauseType type) {
    switch (type) {
      case CauseType.internal:
        return CauseTypeValues.internal;
      case CauseType.external:
        return CauseTypeValues.external;
      case CauseType.mixed:
        return CauseTypeValues.mixed;
      case CauseType.unknown:
        return CauseTypeValues.unknown;
    }
  }

  static TemperatureType _parseTemperatureType(String value) {
    switch (value) {
      case TemperatureTypeValues.hot:
        return TemperatureType.hot;
      case TemperatureTypeValues.normal:
        return TemperatureType.normal;
      case TemperatureTypeValues.cold:
        return TemperatureType.cold;
      default:
        return TemperatureType.unknown;
    }
  }

  static String _temperatureTypeToString(TemperatureType type) {
    switch (type) {
      case TemperatureType.hot:
        return TemperatureTypeValues.hot;
      case TemperatureType.normal:
        return TemperatureTypeValues.normal;
      case TemperatureType.cold:
        return TemperatureTypeValues.cold;
      case TemperatureType.unknown:
        return TemperatureTypeValues.unknown;
    }
  }

  static UrgeOutcome _parseOutcome(String value) {
    switch (value) {
      case UrgeOutcomeValues.survived:
        return UrgeOutcome.survived;
      case UrgeOutcomeValues.failed:
        return UrgeOutcome.failed;
      case UrgeOutcomeValues.grey:
        return UrgeOutcome.grey;
      default:
        return UrgeOutcome.unknown;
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
