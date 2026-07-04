/// Maps between the `work_entries` Drift row and the `WorkEntry` domain
/// entity.
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/delta_text_codec.dart';
import '../../domain/entities/work_entry.dart';

abstract final class WorkEntryMapper {
  static WorkEntry fromRow(WorkEntryRow row) {
    return WorkEntry(
      id: row.id,
      dayPlanId: row.dayPlanId,
      goalId: row.goalId,
      requirementId: row.requirementId,
      startedAt: row.startedAt,
      endedAt: row.endedAt,
      workedMinutes: row.workedMinutes,
      qualityRating: row.qualityRating,
      whatWorkedOn: DeltaTextCodec.decodeToPlainText(row.whatWorkedOnDeltaJson),
      covered: DeltaTextCodec.decodeToPlainText(row.coveredDeltaJson),
      left: DeltaTextCodec.decodeToPlainText(row.leftDeltaJson),
      note: DeltaTextCodec.decodeToPlainText(row.noteDeltaJson),
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static WorkEntriesCompanion toCompanion(WorkEntry entry) {
    return WorkEntriesCompanion(
      id: Value<String>(entry.id),
      dayPlanId: Value<String>(entry.dayPlanId),
      goalId: Value<String?>(entry.goalId),
      requirementId: Value<String?>(entry.requirementId),
      startedAt: Value<DateTime?>(entry.startedAt),
      endedAt: Value<DateTime?>(entry.endedAt),
      workedMinutes: Value<int?>(entry.workedMinutes),
      qualityRating: Value<int?>(entry.qualityRating),
      whatWorkedOnDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(entry.whatWorkedOn)),
      coveredDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(entry.covered)),
      leftDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(entry.left)),
      noteDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(entry.note)),
      createdAt: Value<DateTime>(entry.createdAt),
      updatedAt: Value<DateTime>(entry.updatedAt),
    );
  }
}
