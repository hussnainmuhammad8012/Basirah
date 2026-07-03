/// Defines the `requirements` table (plan section 8.3).
///
/// Requirements support unlimited nesting through `parentRequirementId`
/// (self-referencing foreign key). Requirements are core user records and
/// use soft delete so historical craving/procrastination evidence attached
/// to them remains intact even if the requirement itself is removed.
library;

import 'package:drift/drift.dart';
import 'goals_table.dart';

class RequirementStatusValues {
  static const String notStarted = 'notStarted';
  static const String active = 'active';
  static const String blocked = 'blocked';
  static const String completed = 'completed';
  static const String completedLate = 'completedLate';
  static const String skipped = 'skipped';
}

@DataClassName('RequirementRow')
class Requirements extends Table {
  TextColumn get id => text()();

  TextColumn get goalId =>
      text().references(Goals, #id, onDelete: KeyAction.setNull).nullable()();

  /// Self-reference for nested requirements. Null means top-level.
  TextColumn get parentRequirementId => text()
      .nullable()
      .customConstraint('NULL REFERENCES requirements (id) ON DELETE SET NULL')();

  TextColumn get title => text()();

  TextColumn get descriptionDeltaJson => text().nullable()();
  TextColumn get whyFitsDeltaJson => text().nullable()();

  /// 1-10 importance rating.
  IntColumn get importanceRating => integer().nullable()();

  DateTimeColumn get expectedStartAt => dateTime().nullable()();
  DateTimeColumn get expectedEndAt => dateTime().nullable()();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  TextColumn get status =>
      text().withDefault(const Constant(RequirementStatusValues.notStarted))();

  TextColumn get overallExperienceDeltaJson => text().nullable()();
  TextColumn get lessonsDeltaJson => text().nullable()();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
