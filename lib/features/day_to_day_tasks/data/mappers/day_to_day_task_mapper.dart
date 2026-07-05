import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/day_to_day_task.dart';

abstract final class DayToDayTaskMapper {
  static DayToDayTask fromRow(DayToDayTaskRow row) {
    return DayToDayTask(
      id: row.id,
      title: row.title,
      description: row.descriptionDeltaJson,
      why: row.whyDeltaJson,
      isActive: row.isActive,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
    );
  }

  static DayToDayTasksCompanion toCompanion(DayToDayTask entity) {
    return DayToDayTasksCompanion(
      id: Value<String>(entity.id),
      title: Value<String>(entity.title),
      descriptionDeltaJson: Value<String?>(entity.description),
      whyDeltaJson: Value<String?>(entity.why),
      isActive: Value<bool>(entity.isActive),
      createdAt: Value<DateTime>(entity.createdAt),
      updatedAt: Value<DateTime>(entity.updatedAt),
      deletedAt: Value<DateTime?>(entity.deletedAt),
    );
  }
}
