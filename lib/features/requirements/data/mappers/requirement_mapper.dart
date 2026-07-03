/// Maps between the `requirements` Drift row and the `Requirement` domain
/// entity. See `GoalMapper` for the enum-safety rationale.
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/requirements_table.dart';
import '../../../../core/utils/delta_text_codec.dart';
import '../../domain/entities/requirement.dart';

abstract final class RequirementMapper {
  static Requirement fromRow(RequirementRow row) {
    return Requirement(
      id: row.id,
      goalId: row.goalId,
      parentRequirementId: row.parentRequirementId,
      title: row.title,
      description: DeltaTextCodec.decodeToPlainText(row.descriptionDeltaJson),
      whyFits: DeltaTextCodec.decodeToPlainText(row.whyFitsDeltaJson),
      importanceRating: row.importanceRating,
      expectedStartAt: row.expectedStartAt,
      expectedEndAt: row.expectedEndAt,
      startedAt: row.startedAt,
      completedAt: row.completedAt,
      status: _parseStatus(row.status),
      overallExperience: DeltaTextCodec.decodeToPlainText(row.overallExperienceDeltaJson),
      lessons: DeltaTextCodec.decodeToPlainText(row.lessonsDeltaJson),
      sortOrder: row.sortOrder,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
    );
  }

  static RequirementsCompanion toCompanion(Requirement requirement) {
    return RequirementsCompanion(
      id: Value<String>(requirement.id),
      goalId: Value<String?>(requirement.goalId),
      parentRequirementId: Value<String?>(requirement.parentRequirementId),
      title: Value<String>(requirement.title),
      descriptionDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(requirement.description)),
      whyFitsDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(requirement.whyFits)),
      importanceRating: Value<int?>(requirement.importanceRating),
      expectedStartAt: Value<DateTime?>(requirement.expectedStartAt),
      expectedEndAt: Value<DateTime?>(requirement.expectedEndAt),
      startedAt: Value<DateTime?>(requirement.startedAt),
      completedAt: Value<DateTime?>(requirement.completedAt),
      status: Value<String>(_statusToString(requirement.status)),
      overallExperienceDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(requirement.overallExperience)),
      lessonsDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(requirement.lessons)),
      sortOrder: Value<int>(requirement.sortOrder),
      createdAt: Value<DateTime>(requirement.createdAt),
      updatedAt: Value<DateTime>(requirement.updatedAt),
      deletedAt: Value<DateTime?>(requirement.deletedAt),
    );
  }

  static RequirementStatus _parseStatus(String value) {
    switch (value) {
      case RequirementStatusValues.notStarted:
        return RequirementStatus.notStarted;
      case RequirementStatusValues.active:
        return RequirementStatus.active;
      case RequirementStatusValues.blocked:
        return RequirementStatus.blocked;
      case RequirementStatusValues.completed:
        return RequirementStatus.completed;
      case RequirementStatusValues.completedLate:
        return RequirementStatus.completedLate;
      case RequirementStatusValues.skipped:
        return RequirementStatus.skipped;
      default:
        return RequirementStatus.notStarted;
    }
  }

  static String _statusToString(RequirementStatus status) {
    switch (status) {
      case RequirementStatus.notStarted:
        return RequirementStatusValues.notStarted;
      case RequirementStatus.active:
        return RequirementStatusValues.active;
      case RequirementStatus.blocked:
        return RequirementStatusValues.blocked;
      case RequirementStatus.completed:
        return RequirementStatusValues.completed;
      case RequirementStatus.completedLate:
        return RequirementStatusValues.completedLate;
      case RequirementStatus.skipped:
        return RequirementStatusValues.skipped;
    }
  }
}
