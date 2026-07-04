/// Maps between the `day_targets` Drift row and the `DayTarget` domain
/// entity.
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/day_tables.dart';
import '../../../../core/utils/delta_text_codec.dart';
import '../../domain/entities/day_target.dart';

abstract final class DayTargetMapper {
  static DayTarget fromRow(DayTargetRow row) {
    return DayTarget(
      id: row.id,
      dayPlanId: row.dayPlanId,
      goalId: row.goalId,
      requirementId: row.requirementId,
      plannedMinutes: row.plannedMinutes,
      actualMinutes: row.actualMinutes,
      qualityRating: row.qualityRating,
      note: DeltaTextCodec.decodeToPlainText(row.noteDeltaJson),
      covered: DeltaTextCodec.decodeToPlainText(row.coveredDeltaJson),
      left: DeltaTextCodec.decodeToPlainText(row.leftDeltaJson),
      status: _parseStatus(row.status),
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static DayTargetsCompanion toCompanion(DayTarget target) {
    return DayTargetsCompanion(
      id: Value<String>(target.id),
      dayPlanId: Value<String>(target.dayPlanId),
      goalId: Value<String?>(target.goalId),
      requirementId: Value<String?>(target.requirementId),
      plannedMinutes: Value<int?>(target.plannedMinutes),
      actualMinutes: Value<int?>(target.actualMinutes),
      qualityRating: Value<int?>(target.qualityRating),
      noteDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(target.note)),
      coveredDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(target.covered)),
      leftDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(target.left)),
      status: Value<String>(_statusToString(target.status)),
      createdAt: Value<DateTime>(target.createdAt),
      updatedAt: Value<DateTime>(target.updatedAt),
    );
  }

  static DayTargetStatus _parseStatus(String value) {
    switch (value) {
      case DayTargetStatusValues.pending:
        return DayTargetStatus.pending;
      case DayTargetStatusValues.inProgress:
        return DayTargetStatus.inProgress;
      case DayTargetStatusValues.done:
        return DayTargetStatus.done;
      case DayTargetStatusValues.skipped:
        return DayTargetStatus.skipped;
      default:
        return DayTargetStatus.pending;
    }
  }

  static String _statusToString(DayTargetStatus status) {
    switch (status) {
      case DayTargetStatus.pending:
        return DayTargetStatusValues.pending;
      case DayTargetStatus.inProgress:
        return DayTargetStatusValues.inProgress;
      case DayTargetStatus.done:
        return DayTargetStatusValues.done;
      case DayTargetStatus.skipped:
        return DayTargetStatusValues.skipped;
    }
  }
}
