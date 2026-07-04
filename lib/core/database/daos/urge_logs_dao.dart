/// Data access object for the 90-second timer, craving logs, and
/// procrastination logs tables (plan sections 7.7-7.10).
///
/// One DAO covers all nine tables (`grounding_notes`, `urge_timer_sessions`,
/// `craving_catalog`, `craving_cycles`, `craving_events`,
/// `procrastination_catalog`, `procrastination_cycles`,
/// `procrastination_events`, `cycle_groups`) per the project structure in
/// plan section 6 (`urge_logs_dao.dart`). Methods are grouped by table with
/// a header comment for navigability.
library;

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/urge_tables.dart';

part 'urge_logs_dao.g.dart';

@DriftAccessor(tables: <Type>[
  GroundingNotes,
  UrgeTimerSessions,
  CravingCatalog,
  CravingCycles,
  CravingEvents,
  ProcrastinationCatalog,
  ProcrastinationCycles,
  ProcrastinationEvents,
  CycleGroups,
])
class UrgeLogsDao extends DatabaseAccessor<AppDatabase> with _$UrgeLogsDaoMixin {
  UrgeLogsDao(super.db);

  // ---- Grounding notes ----

  Stream<List<GroundingNoteRow>> watchActiveGroundingNotes() {
    return (select(groundingNotes)
          ..where((GroundingNotes n) => n.isActive.equals(true))
          ..orderBy(<OrderClauseGenerator<GroundingNotes>>[
            (GroundingNotes n) => OrderingTerm.asc(n.sortOrder),
          ]))
        .watch();
  }

  Stream<List<GroundingNoteRow>> watchAllGroundingNotes() {
    return (select(groundingNotes)
          ..orderBy(<OrderClauseGenerator<GroundingNotes>>[
            (GroundingNotes n) => OrderingTerm.asc(n.sortOrder),
          ]))
        .watch();
  }

  Future<int> countGroundingNotes() async {
    final List<GroundingNoteRow> rows = await select(groundingNotes).get();
    return rows.length;
  }

  Future<void> insertGroundingNote(GroundingNotesCompanion entry) =>
      into(groundingNotes).insert(entry);

  Future<bool> updateGroundingNote(GroundingNotesCompanion entry) =>
      update(groundingNotes).replace(entry);

  Future<void> deleteGroundingNote(String id) {
    return (delete(groundingNotes)..where((GroundingNotes n) => n.id.equals(id))).go();
  }

  // ---- Urge timer sessions ----

  Future<void> insertTimerSession(UrgeTimerSessionsCompanion entry) =>
      into(urgeTimerSessions).insert(entry);

  Future<bool> updateTimerSession(UrgeTimerSessionsCompanion entry) =>
      update(urgeTimerSessions).replace(entry);

  Stream<List<UrgeTimerSessionRow>> watchRecentTimerSessions({int limit = 20}) {
    return (select(urgeTimerSessions)
          ..orderBy(<OrderClauseGenerator<UrgeTimerSessions>>[
            (UrgeTimerSessions s) => OrderingTerm.desc(s.startedAt),
          ])
          ..limit(limit))
        .watch();
  }

  // ---- Craving catalog ----

  Stream<List<CravingCatalogRow>> watchActiveCravingCatalog() {
    return (select(cravingCatalog)
          ..where((CravingCatalog c) => c.isActive.equals(true) & c.deletedAt.isNull())
          ..orderBy(<OrderClauseGenerator<CravingCatalog>>[
            (CravingCatalog c) => OrderingTerm.asc(c.name),
          ]))
        .watch();
  }

  Future<CravingCatalogRow?> getCravingCatalogById(String id) {
    return (select(cravingCatalog)..where((CravingCatalog c) => c.id.equals(id))).getSingleOrNull();
  }

  Stream<CravingCatalogRow?> watchCravingCatalogById(String id) {
    return (select(cravingCatalog)..where((CravingCatalog c) => c.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<void> insertCravingCatalog(CravingCatalogCompanion entry) =>
      into(cravingCatalog).insert(entry);

  Future<bool> updateCravingCatalog(CravingCatalogCompanion entry) =>
      update(cravingCatalog).replace(entry);

  Future<void> softDeleteCravingCatalog(String id, DateTime deletedAt) {
    return (update(cravingCatalog)..where((CravingCatalog c) => c.id.equals(id))).write(
      CravingCatalogCompanion(
        deletedAt: Value<DateTime?>(deletedAt),
        updatedAt: Value<DateTime>(deletedAt),
      ),
    );
  }

  // ---- Craving cycles ----

  Stream<List<CravingCycleRow>> watchAllCravingCycles({int limit = 100}) {
    return (select(cravingCycles)
          ..orderBy(<OrderClauseGenerator<CravingCycles>>[
            (CravingCycles c) => OrderingTerm.desc(c.startedAt),
          ])
          ..limit(limit))
        .watch();
  }

  Stream<CravingCycleRow?> watchCravingCycleById(String id) {
    return (select(cravingCycles)..where((CravingCycles c) => c.id.equals(id))).watchSingleOrNull();
  }

  Future<CravingCycleRow?> getCravingCycleById(String id) {
    return (select(cravingCycles)..where((CravingCycles c) => c.id.equals(id))).getSingleOrNull();
  }

  /// Finds the most recent still-active cycle for [catalogId], used to
  /// decide whether a new event should join an existing cycle (plan
  /// section 7.8, craving cycle fields).
  Future<CravingCycleRow?> findActiveCycleForCatalog(String catalogId) {
    return (select(cravingCycles)
          ..where((CravingCycles c) =>
              c.primaryCravingCatalogId.equals(catalogId) &
              c.status.equals(CycleStatusValues.active))
          ..orderBy(<OrderClauseGenerator<CravingCycles>>[
            (CravingCycles c) => OrderingTerm.desc(c.startedAt),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> insertCravingCycle(CravingCyclesCompanion entry) => into(cravingCycles).insert(entry);

  Future<bool> updateCravingCycle(CravingCyclesCompanion entry) =>
      update(cravingCycles).replace(entry);

  // ---- Craving events ----

  Stream<List<CravingEventRow>> watchEventsForCycle(String cycleId) {
    return (select(cravingEvents)
          ..where((CravingEvents e) => e.cravingCycleId.equals(cycleId))
          ..orderBy(<OrderClauseGenerator<CravingEvents>>[
            (CravingEvents e) => OrderingTerm.asc(e.sequenceInCycle),
          ]))
        .watch();
  }

  Future<List<CravingEventRow>> getEventsForCycle(String cycleId) {
    return (select(cravingEvents)
          ..where((CravingEvents e) => e.cravingCycleId.equals(cycleId))
          ..orderBy(<OrderClauseGenerator<CravingEvents>>[
            (CravingEvents e) => OrderingTerm.asc(e.sequenceInCycle),
          ]))
        .get();
  }

  Future<CravingEventRow?> getLastEventForCycle(String cycleId) {
    return (select(cravingEvents)
          ..where((CravingEvents e) => e.cravingCycleId.equals(cycleId))
          ..orderBy(<OrderClauseGenerator<CravingEvents>>[
            (CravingEvents e) => OrderingTerm.desc(e.occurredAt),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Stream<List<CravingEventRow>> watchRecentCravingEvents({int limit = 50}) {
    return (select(cravingEvents)
          ..orderBy(<OrderClauseGenerator<CravingEvents>>[
            (CravingEvents e) => OrderingTerm.desc(e.occurredAt),
          ])
          ..limit(limit))
        .watch();
  }

  Future<void> insertCravingEvent(CravingEventsCompanion entry) => into(cravingEvents).insert(entry);

  // ---- Procrastination catalog ----

  Stream<List<ProcrastinationCatalogRow>> watchActiveProcrastinationCatalog() {
    return (select(procrastinationCatalog)
          ..where((ProcrastinationCatalog c) => c.isActive.equals(true) & c.deletedAt.isNull())
          ..orderBy(<OrderClauseGenerator<ProcrastinationCatalog>>[
            (ProcrastinationCatalog c) => OrderingTerm.asc(c.name),
          ]))
        .watch();
  }

  Future<ProcrastinationCatalogRow?> getProcrastinationCatalogById(String id) {
    return (select(procrastinationCatalog)..where((ProcrastinationCatalog c) => c.id.equals(id)))
        .getSingleOrNull();
  }

  Stream<ProcrastinationCatalogRow?> watchProcrastinationCatalogById(String id) {
    return (select(procrastinationCatalog)..where((ProcrastinationCatalog c) => c.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<void> insertProcrastinationCatalog(ProcrastinationCatalogCompanion entry) =>
      into(procrastinationCatalog).insert(entry);

  Future<bool> updateProcrastinationCatalog(ProcrastinationCatalogCompanion entry) =>
      update(procrastinationCatalog).replace(entry);

  Future<void> softDeleteProcrastinationCatalog(String id, DateTime deletedAt) {
    return (update(procrastinationCatalog)..where((ProcrastinationCatalog c) => c.id.equals(id)))
        .write(
      ProcrastinationCatalogCompanion(
        deletedAt: Value<DateTime?>(deletedAt),
        updatedAt: Value<DateTime>(deletedAt),
      ),
    );
  }

  // ---- Procrastination cycles ----

  Stream<List<ProcrastinationCycleRow>> watchAllProcrastinationCycles({int limit = 100}) {
    return (select(procrastinationCycles)
          ..orderBy(<OrderClauseGenerator<ProcrastinationCycles>>[
            (ProcrastinationCycles c) => OrderingTerm.desc(c.startedAt),
          ])
          ..limit(limit))
        .watch();
  }

  Stream<ProcrastinationCycleRow?> watchProcrastinationCycleById(String id) {
    return (select(procrastinationCycles)..where((ProcrastinationCycles c) => c.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<ProcrastinationCycleRow?> getProcrastinationCycleById(String id) {
    return (select(procrastinationCycles)..where((ProcrastinationCycles c) => c.id.equals(id)))
        .getSingleOrNull();
  }

  /// Finds the most recent still-active cycle for the same
  /// goal/requirement, used to decide whether a new procrastination event
  /// should join an existing cycle (plan section 7.9).
  Future<ProcrastinationCycleRow?> findActiveCycleForOwner({
    String? goalId,
    String? requirementId,
  }) {
    return (select(procrastinationCycles)
          ..where((ProcrastinationCycles c) =>
              c.status.equals(CycleStatusValues.active) &
              (goalId != null ? c.goalId.equals(goalId) : c.goalId.isNull()) &
              (requirementId != null
                  ? c.requirementId.equals(requirementId)
                  : c.requirementId.isNull()))
          ..orderBy(<OrderClauseGenerator<ProcrastinationCycles>>[
            (ProcrastinationCycles c) => OrderingTerm.desc(c.startedAt),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> insertProcrastinationCycle(ProcrastinationCyclesCompanion entry) =>
      into(procrastinationCycles).insert(entry);

  Future<bool> updateProcrastinationCycle(ProcrastinationCyclesCompanion entry) =>
      update(procrastinationCycles).replace(entry);

  // ---- Procrastination events ----

  Stream<List<ProcrastinationEventRow>> watchEventsForProcrastinationCycle(String cycleId) {
    return (select(procrastinationEvents)
          ..where((ProcrastinationEvents e) => e.procrastinationCycleId.equals(cycleId))
          ..orderBy(<OrderClauseGenerator<ProcrastinationEvents>>[
            (ProcrastinationEvents e) => OrderingTerm.asc(e.sequenceInCycle),
          ]))
        .watch();
  }

  Future<List<ProcrastinationEventRow>> getEventsForProcrastinationCycle(String cycleId) {
    return (select(procrastinationEvents)
          ..where((ProcrastinationEvents e) => e.procrastinationCycleId.equals(cycleId))
          ..orderBy(<OrderClauseGenerator<ProcrastinationEvents>>[
            (ProcrastinationEvents e) => OrderingTerm.asc(e.sequenceInCycle),
          ]))
        .get();
  }

  Future<ProcrastinationEventRow?> getLastEventForProcrastinationCycle(String cycleId) {
    return (select(procrastinationEvents)
          ..where((ProcrastinationEvents e) => e.procrastinationCycleId.equals(cycleId))
          ..orderBy(<OrderClauseGenerator<ProcrastinationEvents>>[
            (ProcrastinationEvents e) => OrderingTerm.desc(e.startedAt),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Stream<List<ProcrastinationEventRow>> watchRecentProcrastinationEvents({int limit = 50}) {
    return (select(procrastinationEvents)
          ..orderBy(<OrderClauseGenerator<ProcrastinationEvents>>[
            (ProcrastinationEvents e) => OrderingTerm.desc(e.startedAt),
          ])
          ..limit(limit))
        .watch();
  }

  Future<void> insertProcrastinationEvent(ProcrastinationEventsCompanion entry) =>
      into(procrastinationEvents).insert(entry);

  // ---- Cycle groups ----

  Stream<List<CycleGroupRow>> watchActiveCycleGroups() {
    return (select(cycleGroups)
          ..where((CycleGroups g) => g.isActive.equals(true) & g.deletedAt.isNull())
          ..orderBy(<OrderClauseGenerator<CycleGroups>>[
            (CycleGroups g) => OrderingTerm.asc(g.name),
          ]))
        .watch();
  }

  Future<CycleGroupRow?> getCycleGroupById(String id) {
    return (select(cycleGroups)..where((CycleGroups g) => g.id.equals(id))).getSingleOrNull();
  }

  Future<void> insertCycleGroup(CycleGroupsCompanion entry) => into(cycleGroups).insert(entry);

  Future<bool> updateCycleGroup(CycleGroupsCompanion entry) => update(cycleGroups).replace(entry);

  Future<void> softDeleteCycleGroup(String id, DateTime deletedAt) {
    return (update(cycleGroups)..where((CycleGroups g) => g.id.equals(id))).write(
      CycleGroupsCompanion(
        deletedAt: Value<DateTime?>(deletedAt),
        updatedAt: Value<DateTime>(deletedAt),
      ),
    );
  }
}
