/// Maps between the `urge_timer_sessions` Drift row and the
/// [UrgeTimerSession] domain entity.
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/urge_tables.dart';
import '../../../../core/domain/urge_enums.dart';
import '../../domain/entities/urge_timer_session.dart';

abstract final class UrgeTimerSessionMapper {
  static UrgeTimerSession fromRow(UrgeTimerSessionRow row) {
    return UrgeTimerSession(
      id: row.id,
      startedAt: row.startedAt,
      endedAt: row.endedAt,
      completedDurationSeconds: row.completedDurationSeconds,
      wasCompleted: row.wasCompleted,
      wasInterrupted: row.wasInterrupted,
      initialIntensity: row.initialIntensity,
      midIntensity: row.midIntensity,
      finalIntensity: row.finalIntensity,
      outcome: _parseOutcome(row.outcome),
      selectedType: _parseSelectedType(row.selectedType),
      cravingCycleId: row.cravingCycleId,
      cravingEventId: row.cravingEventId,
      procrastinationCycleId: row.procrastinationCycleId,
      procrastinationEventId: row.procrastinationEventId,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static UrgeTimerSessionsCompanion toCompanion(UrgeTimerSession session) {
    return UrgeTimerSessionsCompanion(
      id: Value<String>(session.id),
      startedAt: Value<DateTime>(session.startedAt),
      endedAt: Value<DateTime?>(session.endedAt),
      completedDurationSeconds: Value<int?>(session.completedDurationSeconds),
      wasCompleted: Value<bool>(session.wasCompleted),
      wasInterrupted: Value<bool>(session.wasInterrupted),
      initialIntensity: Value<int?>(session.initialIntensity),
      midIntensity: Value<int?>(session.midIntensity),
      finalIntensity: Value<int?>(session.finalIntensity),
      outcome: Value<String>(_outcomeToString(session.outcome)),
      selectedType: Value<String>(_selectedTypeToString(session.selectedType)),
      cravingCycleId: Value<String?>(session.cravingCycleId),
      cravingEventId: Value<String?>(session.cravingEventId),
      procrastinationCycleId: Value<String?>(session.procrastinationCycleId),
      procrastinationEventId: Value<String?>(session.procrastinationEventId),
      createdAt: Value<DateTime>(session.createdAt),
      updatedAt: Value<DateTime>(session.updatedAt),
    );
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

  static TimerSelectedType _parseSelectedType(String value) {
    switch (value) {
      case TimerSelectedTypeValues.craving:
        return TimerSelectedType.craving;
      case TimerSelectedTypeValues.procrastination:
        return TimerSelectedType.procrastination;
      default:
        return TimerSelectedType.unspecified;
    }
  }

  static String _selectedTypeToString(TimerSelectedType type) {
    switch (type) {
      case TimerSelectedType.craving:
        return TimerSelectedTypeValues.craving;
      case TimerSelectedType.procrastination:
        return TimerSelectedTypeValues.procrastination;
      case TimerSelectedType.unspecified:
        return TimerSelectedTypeValues.unspecified;
    }
  }
}
