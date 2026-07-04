/// Maps between the `day_commitments` Drift row and the `DayCommitment`
/// domain entity.
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/day_tables.dart';
import '../../../../core/utils/delta_text_codec.dart';
import '../../domain/entities/day_commitment.dart';

abstract final class DayCommitmentMapper {
  static DayCommitment fromRow(DayCommitmentRow row) {
    return DayCommitment(
      id: row.id,
      dayPlanId: row.dayPlanId,
      title: row.title,
      details: DeltaTextCodec.decodeToPlainText(row.detailsDeltaJson),
      linkedGoalId: row.linkedGoalId,
      linkedRequirementId: row.linkedRequirementId,
      status: _parseStatus(row.status),
      resultNote: DeltaTextCodec.decodeToPlainText(row.resultNoteDeltaJson),
      sortOrder: row.sortOrder,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static DayCommitmentsCompanion toCompanion(DayCommitment commitment) {
    return DayCommitmentsCompanion(
      id: Value<String>(commitment.id),
      dayPlanId: Value<String>(commitment.dayPlanId),
      title: Value<String>(commitment.title),
      detailsDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(commitment.details)),
      linkedGoalId: Value<String?>(commitment.linkedGoalId),
      linkedRequirementId: Value<String?>(commitment.linkedRequirementId),
      status: Value<String>(_statusToString(commitment.status)),
      resultNoteDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(commitment.resultNote)),
      sortOrder: Value<int>(commitment.sortOrder),
      createdAt: Value<DateTime>(commitment.createdAt),
      updatedAt: Value<DateTime>(commitment.updatedAt),
    );
  }

  static CommitmentStatus _parseStatus(String value) {
    switch (value) {
      case CommitmentStatusValues.pending:
        return CommitmentStatus.pending;
      case CommitmentStatusValues.done:
        return CommitmentStatus.done;
      case CommitmentStatusValues.partial:
        return CommitmentStatus.partial;
      case CommitmentStatusValues.missed:
        return CommitmentStatus.missed;
      default:
        return CommitmentStatus.pending;
    }
  }

  static String _statusToString(CommitmentStatus status) {
    switch (status) {
      case CommitmentStatus.pending:
        return CommitmentStatusValues.pending;
      case CommitmentStatus.done:
        return CommitmentStatusValues.done;
      case CommitmentStatus.partial:
        return CommitmentStatusValues.partial;
      case CommitmentStatus.missed:
        return CommitmentStatusValues.missed;
    }
  }
}
