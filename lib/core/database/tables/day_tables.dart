/// Defines day-planning tables: `day_plans`, `day_targets`,
/// `day_commitments`, `work_entries` (plan section 8.3 and module 7.6).
///
/// `day_targets`, `day_commitments`, and `work_entries` are tightly owned
/// by their parent `day_plans` row, so they cascade delete with the day.
/// Links to goals/requirements stay nullable with `SET NULL` so deleting a
/// goal/requirement never destroys historical day records.
library;

import 'package:drift/drift.dart';
import 'goals_table.dart';
import 'requirements_table.dart';

class DayTypeValues {
  static const String singleGoal = 'singleGoal';
  static const String multiGoal = 'multiGoal';
  static const String singleRequirement = 'singleRequirement';
  static const String multiRequirement = 'multiRequirement';
}

class DayStatusValues {
  static const String planned = 'planned';
  static const String active = 'active';
  static const String reviewDue = 'reviewDue';
  static const String completed = 'completed';
  static const String missed = 'missed';
}

class CommitmentStatusValues {
  static const String pending = 'pending';
  static const String done = 'done';
  static const String partial = 'partial';
  static const String missed = 'missed';
}

class DayTargetStatusValues {
  static const String pending = 'pending';
  static const String inProgress = 'inProgress';
  static const String done = 'done';
  static const String skipped = 'skipped';
}

@DataClassName('DayPlanRow')
class DayPlans extends Table {
  TextColumn get id => text()();

  /// Local calendar date (time truncated to midnight) this plan belongs to.
  DateTimeColumn get localDate => dateTime()();

  TextColumn get dayType => text().withDefault(const Constant(DayTypeValues.singleGoal))();

  TextColumn get title => text().nullable()();

  DateTimeColumn get plannedStartAt => dateTime().nullable()();
  DateTimeColumn get plannedEndAt => dateTime().nullable()();
  DateTimeColumn get endOfDayAt => dateTime().nullable()();

  TextColumn get status => text().withDefault(const Constant(DayStatusValues.planned))();

  TextColumn get summaryDeltaJson => text().nullable()();
  TextColumn get reflectionDeltaJson => text().nullable()();
  TextColumn get tomorrowRiskDeltaJson => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('DayTargetRow')
class DayTargets extends Table {
  TextColumn get id => text()();

  TextColumn get dayPlanId =>
      text().references(DayPlans, #id, onDelete: KeyAction.cascade)();

  TextColumn get goalId =>
      text().nullable().references(Goals, #id, onDelete: KeyAction.setNull)();

  TextColumn get requirementId =>
      text().nullable().references(Requirements, #id, onDelete: KeyAction.setNull)();

  IntColumn get plannedMinutes => integer().nullable()();
  IntColumn get actualMinutes => integer().nullable()();

  /// 1-10 quality-of-time rating.
  IntColumn get qualityRating => integer().nullable()();

  TextColumn get noteDeltaJson => text().nullable()();
  TextColumn get coveredDeltaJson => text().nullable()();
  TextColumn get leftDeltaJson => text().nullable()();

  TextColumn get status => text().withDefault(const Constant(DayTargetStatusValues.pending))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('DayCommitmentRow')
class DayCommitments extends Table {
  TextColumn get id => text()();

  TextColumn get dayPlanId =>
      text().references(DayPlans, #id, onDelete: KeyAction.cascade)();

  TextColumn get title => text()();
  TextColumn get detailsDeltaJson => text().nullable()();

  TextColumn get linkedGoalId =>
      text().nullable().references(Goals, #id, onDelete: KeyAction.setNull)();
  TextColumn get linkedRequirementId =>
      text().nullable().references(Requirements, #id, onDelete: KeyAction.setNull)();

  TextColumn get status =>
      text().withDefault(const Constant(CommitmentStatusValues.pending))();

  TextColumn get resultNoteDeltaJson => text().nullable()();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('WorkEntryRow')
class WorkEntries extends Table {
  TextColumn get id => text()();

  TextColumn get dayPlanId =>
      text().references(DayPlans, #id, onDelete: KeyAction.cascade)();

  TextColumn get goalId =>
      text().nullable().references(Goals, #id, onDelete: KeyAction.setNull)();
  TextColumn get requirementId =>
      text().nullable().references(Requirements, #id, onDelete: KeyAction.setNull)();

  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get endedAt => dateTime().nullable()();

  IntColumn get workedMinutes => integer().nullable()();

  /// 1-10 quality-of-time rating.
  IntColumn get qualityRating => integer().nullable()();

  TextColumn get whatWorkedOnDeltaJson => text().nullable()();
  TextColumn get coveredDeltaJson => text().nullable()();
  TextColumn get leftDeltaJson => text().nullable()();
  TextColumn get noteDeltaJson => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
