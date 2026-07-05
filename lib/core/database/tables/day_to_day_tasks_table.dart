/// Defines tables for habitual tasks: `day_to_day_tasks` and `day_to_day_task_assignments`.
library;

import 'package:drift/drift.dart';
import 'day_tables.dart';

/// Supported status values for day-to-day tasks.
class DayToDayTaskStatusValues {
  static const String pending = 'pending';
  static const String followed = 'followed';
  static const String partiallyFollowed = 'partiallyFollowed';
  static const String skipped = 'skipped';
  static const String didNotFollow = 'didNotFollow';
}

@DataClassName('DayToDayTaskRow')
class DayToDayTasks extends Table {
  TextColumn get id => text()();

  TextColumn get title => text()();

  /// Rich text description of the task (Quill Delta JSON).
  TextColumn get descriptionDeltaJson => text().nullable()();

  /// Rich text explaining why this task is set (Quill Delta JSON, optional).
  TextColumn get whyDeltaJson => text().nullable()();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('DayToDayTaskAssignmentRow')
class DayToDayTaskAssignments extends Table {
  TextColumn get id => text()();

  TextColumn get dayPlanId =>
      text().references(DayPlans, #id, onDelete: KeyAction.cascade)();

  TextColumn get taskId =>
      text().nullable().references(DayToDayTasks, #id, onDelete: KeyAction.setNull)();

  /// Snapped copy of the title in case the parent template is deleted/renamed.
  TextColumn get title => text()();

  TextColumn get status =>
      text().withDefault(const Constant(DayToDayTaskStatusValues.pending))();

  TextColumn get justificationDeltaJson => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
