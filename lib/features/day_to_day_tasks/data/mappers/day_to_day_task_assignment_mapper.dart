import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/day_to_day_tasks_table.dart';
import '../../domain/entities/day_to_day_task_assignment.dart';

abstract final class DayToDayTaskAssignmentMapper {
  static DayToDayTaskAssignment fromRow(DayToDayTaskAssignmentRow row) {
    return DayToDayTaskAssignment(
      id: row.id,
      dayPlanId: row.dayPlanId,
      taskId: row.taskId,
      title: row.title,
      status: _parseStatus(row.status),
      justification: row.justificationDeltaJson,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static DayToDayTaskAssignmentsCompanion toCompanion(DayToDayTaskAssignment entity) {
    return DayToDayTaskAssignmentsCompanion(
      id: Value<String>(entity.id),
      dayPlanId: Value<String>(entity.dayPlanId),
      taskId: Value<String?>(entity.taskId),
      title: Value<String>(entity.title),
      status: Value<String>(_statusToString(entity.status)),
      justificationDeltaJson: Value<String?>(entity.justification),
      createdAt: Value<DateTime>(entity.createdAt),
      updatedAt: Value<DateTime>(entity.updatedAt),
    );
  }

  static DayToDayTaskStatus _parseStatus(String val) {
    return switch (val) {
      DayToDayTaskStatusValues.followed => DayToDayTaskStatus.followed,
      DayToDayTaskStatusValues.partiallyFollowed => DayToDayTaskStatus.partiallyFollowed,
      DayToDayTaskStatusValues.skipped => DayToDayTaskStatus.skipped,
      DayToDayTaskStatusValues.didNotFollow => DayToDayTaskStatus.didNotFollow,
      _ => DayToDayTaskStatus.pending,
    };
  }

  static String _statusToString(DayToDayTaskStatus status) {
    return switch (status) {
      DayToDayTaskStatus.followed => DayToDayTaskStatusValues.followed,
      DayToDayTaskStatus.partiallyFollowed => DayToDayTaskStatusValues.partiallyFollowed,
      DayToDayTaskStatus.skipped => DayToDayTaskStatusValues.skipped,
      DayToDayTaskStatus.didNotFollow => DayToDayTaskStatusValues.didNotFollow,
      DayToDayTaskStatus.pending => DayToDayTaskStatusValues.pending,
    };
  }
}
