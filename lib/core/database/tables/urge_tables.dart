/// Defines urge-timer, craving, procrastination, and cycle-group tables
/// (plan sections 7.7-7.10 and 8.3).
///
/// Craving/procrastination catalogs and cycle groups are core user records
/// and use soft delete. Cycles and events are historical evidence and are
/// never soft-deleted by the app; they only lose optional links (catalog,
/// cycle group, goal, requirement, day) via `SET NULL` if a parent record
/// is hard-deleted.
library;

import 'package:drift/drift.dart';
import 'goals_table.dart';
import 'requirements_table.dart';
import 'day_tables.dart';

class CycleStatusValues {
  static const String active = 'active';
  static const String resolved = 'resolved';
  static const String abandoned = 'abandoned';
  static const String unresolved = 'unresolved';
}

class CycleGroupTypeValues {
  static const String craving = 'craving';
  static const String procrastination = 'procrastination';
  static const String mixed = 'mixed';
}

class UrgeOutcomeValues {
  static const String survived = 'survived';
  static const String failed = 'failed';
  static const String grey = 'grey';
  static const String unknown = 'unknown';
}

class CauseTypeValues {
  static const String internal = 'internal';
  static const String external = 'external';
  static const String mixed = 'mixed';
  static const String unknown = 'unknown';
}

class TemperatureTypeValues {
  static const String hot = 'hot';
  static const String normal = 'normal';
  static const String cold = 'cold';
  static const String unknown = 'unknown';
}

class ProcrastinationOutcomeValues {
  static const String returnedToWork = 'returnedToWork';
  static const String delayedButCompleted = 'delayedButCompleted';
  static const String lostSession = 'lostSession';
  static const String unresolved = 'unresolved';
}

/// Which flow the 90-second timer was ultimately used for.
class TimerSelectedTypeValues {
  static const String craving = 'craving';
  static const String procrastination = 'procrastination';
  static const String unspecified = 'unspecified';
}

@DataClassName('GroundingNoteRow')
class GroundingNotes extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().nullable()();
  TextColumn get body => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('CravingCatalogRow')
class CravingCatalog extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get explanationDeltaJson => text().nullable()();
  TextColumn get category => text().nullable()();
  TextColumn get defaultCopingNoteDeltaJson => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('ProcrastinationCatalogRow')
class ProcrastinationCatalog extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get descriptionDeltaJson => text().nullable()();
  TextColumn get commonCauseDeltaJson => text().nullable()();
  TextColumn get suggestedFixDeltaJson => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('CycleGroupRow')
class CycleGroups extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get descriptionDeltaJson => text().nullable()();
  TextColumn get groupType =>
      text().withDefault(const Constant(CycleGroupTypeValues.mixed))();
  IntColumn get colorValue => integer().nullable()();
  TextColumn get iconName => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('CravingCycleRow')
class CravingCycles extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().nullable()();

  TextColumn get primaryCravingCatalogId =>
      text().nullable().references(CravingCatalog, #id, onDelete: KeyAction.setNull)();
  TextColumn get cycleGroupId =>
      text().nullable().references(CycleGroups, #id, onDelete: KeyAction.setNull)();
  TextColumn get dayPlanId =>
      text().nullable().references(DayPlans, #id, onDelete: KeyAction.setNull)();
  TextColumn get goalId =>
      text().nullable().references(Goals, #id, onDelete: KeyAction.setNull)();
  TextColumn get requirementId =>
      text().nullable().references(Requirements, #id, onDelete: KeyAction.setNull)();

  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();

  TextColumn get status => text().withDefault(const Constant(CycleStatusValues.active))();

  TextColumn get mainTriggerDeltaJson => text().nullable()();
  TextColumn get finalOutcome => text().nullable()();
  TextColumn get reflectionDeltaJson => text().nullable()();
  TextColumn get whatStoppedItDeltaJson => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('CravingEventRow')
class CravingEvents extends Table {
  TextColumn get id => text()();

  TextColumn get cravingCatalogId =>
      text().nullable().references(CravingCatalog, #id, onDelete: KeyAction.setNull)();
  TextColumn get cravingCycleId =>
      text().nullable().references(CravingCycles, #id, onDelete: KeyAction.setNull)();
  TextColumn get dayPlanId =>
      text().nullable().references(DayPlans, #id, onDelete: KeyAction.setNull)();
  TextColumn get goalId =>
      text().nullable().references(Goals, #id, onDelete: KeyAction.setNull)();
  TextColumn get requirementId =>
      text().nullable().references(Requirements, #id, onDelete: KeyAction.setNull)();

  /// Free-text craving name, used when not linked to a catalog item.
  TextColumn get freeTextName => text().nullable()();

  DateTimeColumn get occurredAt => dateTime()();

  /// Sequence number inside the cycle (1-based). Null if not in a cycle.
  IntColumn get sequenceInCycle => integer().nullable()();

  TextColumn get causeType => text().withDefault(const Constant(CauseTypeValues.unknown))();
  TextColumn get locationText => text().nullable()();
  TextColumn get environmentDeltaJson => text().nullable()();
  IntColumn get peopleAroundCount => integer().nullable()();
  TextColumn get temperatureType =>
      text().withDefault(const Constant(TemperatureTypeValues.unknown))();
  TextColumn get triggerDeltaJson => text().nullable()();

  /// 1-10 intensity rating.
  IntColumn get intensityRating => integer().nullable()();

  TextColumn get outcome => text().withDefault(const Constant(UrgeOutcomeValues.unknown))();

  TextColumn get whatHappenedDeltaJson => text().nullable()();
  TextColumn get experienceDeltaJson => text().nullable()();
  TextColumn get whatHelpedDeltaJson => text().nullable()();
  TextColumn get whatMadeWorseDeltaJson => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('ProcrastinationCycleRow')
class ProcrastinationCycles extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().nullable()();

  TextColumn get primaryProcrastinationCatalogId => text()
      .nullable()
      .references(ProcrastinationCatalog, #id, onDelete: KeyAction.setNull)();
  TextColumn get cycleGroupId =>
      text().nullable().references(CycleGroups, #id, onDelete: KeyAction.setNull)();
  TextColumn get dayPlanId =>
      text().nullable().references(DayPlans, #id, onDelete: KeyAction.setNull)();
  TextColumn get goalId =>
      text().nullable().references(Goals, #id, onDelete: KeyAction.setNull)();
  TextColumn get requirementId =>
      text().nullable().references(Requirements, #id, onDelete: KeyAction.setNull)();

  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();

  TextColumn get status => text().withDefault(const Constant(CycleStatusValues.active))();

  TextColumn get mainDelayedPartDeltaJson => text().nullable()();
  TextColumn get mainRepeatReasonDeltaJson => text().nullable()();
  TextColumn get finalOutcome => text().nullable()();
  TextColumn get whatBrokeCycleDeltaJson => text().nullable()();
  TextColumn get reflectionDeltaJson => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('ProcrastinationEventRow')
class ProcrastinationEvents extends Table {
  TextColumn get id => text()();

  TextColumn get procrastinationCatalogId => text()
      .nullable()
      .references(ProcrastinationCatalog, #id, onDelete: KeyAction.setNull)();
  TextColumn get procrastinationCycleId => text()
      .nullable()
      .references(ProcrastinationCycles, #id, onDelete: KeyAction.setNull)();
  TextColumn get dayPlanId =>
      text().nullable().references(DayPlans, #id, onDelete: KeyAction.setNull)();
  TextColumn get goalId =>
      text().nullable().references(Goals, #id, onDelete: KeyAction.setNull)();
  TextColumn get requirementId =>
      text().nullable().references(Requirements, #id, onDelete: KeyAction.setNull)();

  DateTimeColumn get startedAt => dateTime()();
  IntColumn get sequenceInCycle => integer().nullable()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  IntColumn get durationMinutes => integer().nullable()();

  TextColumn get requirementPartDeltaJson => text().nullable()();
  TextColumn get whyThisPartCausedDelayDeltaJson => text().nullable()();

  TextColumn get emotionalState => text().nullable()();

  /// 1-10 ratings.
  IntColumn get difficultyRating => integer().nullable()();
  IntColumn get clarityRating => integer().nullable()();
  IntColumn get energyRating => integer().nullable()();

  TextColumn get whatFixedItDeltaJson => text().nullable()();
  TextColumn get howReturnedDeltaJson => text().nullable()();

  TextColumn get outcome =>
      text().withDefault(const Constant(ProcrastinationOutcomeValues.unresolved))();

  TextColumn get noteDeltaJson => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('UrgeTimerSessionRow')
class UrgeTimerSessions extends Table {
  TextColumn get id => text()();

  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  IntColumn get completedDurationSeconds => integer().nullable()();
  BoolColumn get wasCompleted => boolean().withDefault(const Constant(false))();
  BoolColumn get wasInterrupted => boolean().withDefault(const Constant(false))();

  IntColumn get initialIntensity => integer().nullable()();
  IntColumn get midIntensity => integer().nullable()();
  IntColumn get finalIntensity => integer().nullable()();

  TextColumn get outcome => text().withDefault(const Constant(UrgeOutcomeValues.unknown))();
  TextColumn get selectedType =>
      text().withDefault(const Constant(TimerSelectedTypeValues.unspecified))();

  TextColumn get cravingCycleId =>
      text().nullable().references(CravingCycles, #id, onDelete: KeyAction.setNull)();
  TextColumn get cravingEventId =>
      text().nullable().references(CravingEvents, #id, onDelete: KeyAction.setNull)();
  TextColumn get procrastinationCycleId => text()
      .nullable()
      .references(ProcrastinationCycles, #id, onDelete: KeyAction.setNull)();
  TextColumn get procrastinationEventId => text()
      .nullable()
      .references(ProcrastinationEvents, #id, onDelete: KeyAction.setNull)();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
