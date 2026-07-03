/// Defines the `goals` table (plan section 8.3).
///
/// Goals are core user records and use soft delete (`deletedAt`) rather
/// than hard delete, per the data integrity rules in section 8.2: deleting
/// a goal must never silently remove historical craving/procrastination
/// evidence linked to it.
library;

import 'package:drift/drift.dart';

/// Goal status values. Stored as stable lowercase strings (never renamed;
/// see "Enum stability" in the plan). New statuses should only be added,
/// never redefined.
class GoalStatusValues {
  static const String draft = 'draft';
  static const String active = 'active';
  static const String paused = 'paused';
  static const String completed = 'completed';
  static const String failed = 'failed';
  static const String abandoned = 'abandoned';
}

/// Minimum-hours period values for a goal's workload target.
class MinimumHoursPeriodValues {
  static const String perDay = 'perDay';
  static const String perWeek = 'perWeek';
  static const String total = 'total';
}

/// Progress strategy values describing how goal progress is computed.
class ProgressStrategyValues {
  static const String manual = 'manual';
  static const String basedOnRequirements = 'basedOnRequirements';
  static const String basedOnWorkedHours = 'basedOnWorkedHours';
}

@DataClassName('GoalRow')
class Goals extends Table {
  TextColumn get id => text()();

  TextColumn get title => text()();

  /// Rich text (Quill Delta JSON) describing what the goal is.
  TextColumn get descriptionDeltaJson => text().nullable()();

  /// Rich text explaining why this goal was set.
  TextColumn get whyDeltaJson => text().nullable()();

  /// Rich text describing how the goal will be fulfilled.
  TextColumn get fulfillmentPlanDeltaJson => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get expectedStartAt => dateTime().nullable()();

  DateTimeColumn get expectedEndAt => dateTime().nullable()();

  RealColumn get minimumHoursValue => real().nullable()();

  TextColumn get minimumHoursPeriod => text().nullable()();

  /// Bitmask of active days of week, bit 0 = Monday ... bit 6 = Sunday.
  /// `null`/127 means all days are active.
  IntColumn get activeDaysMask => integer().withDefault(const Constant(127))();

  TextColumn get status => text().withDefault(const Constant(GoalStatusValues.draft))();

  TextColumn get progressStrategy =>
      text().withDefault(const Constant(ProgressStrategyValues.basedOnRequirements))();

  DateTimeColumn get completedAt => dateTime().nullable()();

  TextColumn get finalResultDeltaJson => text().nullable()();
  TextColumn get lessonsDeltaJson => text().nullable()();
  TextColumn get mistakesToAvoidDeltaJson => text().nullable()();
  TextColumn get futureImprovementsDeltaJson => text().nullable()();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  DateTimeColumn get updatedAt => dateTime()();

  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
