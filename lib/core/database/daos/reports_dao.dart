/// Data access object for the `reports` table (export history) plus the
/// read-only, scoped queries report builders need (plan section 7.12 and
/// 8.3).
///
/// The scoped queries here (`getCravingEventsForGoal`, `getWorkEntriesInRange`,
/// etc.) intentionally return flat, unaggregated rows: aggregation for
/// reports happens in the `Build*ReportUseCase`s so the same fetched data
/// can be reshaped differently per report type without extra queries.
/// This mirrors `MetricsDao`, which aggregates instead — the two DAOs
/// solve different problems (dashboard numbers vs. full historical
/// listings) even though they read overlapping tables.
library;

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/backup_tables.dart';
import '../tables/day_tables.dart';
import '../tables/urge_tables.dart';

part 'reports_dao.g.dart';

@DriftAccessor(tables: <Type>[
  Reports,
  DayPlans,
  DayTargets,
  DayCommitments,
  WorkEntries,
  CravingCycles,
  CravingEvents,
  ProcrastinationCycles,
  ProcrastinationEvents,
])
class ReportsDao extends DatabaseAccessor<AppDatabase> with _$ReportsDaoMixin {
  ReportsDao(super.db);

  // ---- Report export history (`reports` table) ----

  Future<void> insertReportRecord(ReportsCompanion entry) => into(reports).insert(entry);

  Stream<List<ReportRow>> watchRecentReports({int limit = 50}) {
    return (select(reports)
          ..orderBy(<OrderClauseGenerator<Reports>>[(Reports r) => OrderingTerm.desc(r.createdAt)])
          ..limit(limit))
        .watch();
  }

  Future<void> deleteReportRecord(String id) {
    return (delete(reports)..where((Reports r) => r.id.equals(id))).go();
  }

  // ---- Day-scoped data (daily report) ----

  Future<List<DayTargetRow>> getDayTargetsForDay(String dayPlanId) {
    return (select(dayTargets)..where((DayTargets t) => t.dayPlanId.equals(dayPlanId))).get();
  }

  Future<List<DayCommitmentRow>> getDayCommitmentsForDay(String dayPlanId) {
    return (select(dayCommitments)
          ..where((DayCommitments c) => c.dayPlanId.equals(dayPlanId))
          ..orderBy(<OrderClauseGenerator<DayCommitments>>[
            (DayCommitments c) => OrderingTerm.asc(c.sortOrder),
          ]))
        .get();
  }

  Future<List<WorkEntryRow>> getWorkEntriesForDay(String dayPlanId) {
    return (select(workEntries)..where((WorkEntries w) => w.dayPlanId.equals(dayPlanId))).get();
  }

  Future<List<CravingEventRow>> getCravingEventsForDay(String dayPlanId) {
    return (select(cravingEvents)..where((CravingEvents e) => e.dayPlanId.equals(dayPlanId))).get();
  }

  Future<List<CravingCycleRow>> getCravingCyclesForDay(String dayPlanId) {
    return (select(cravingCycles)..where((CravingCycles c) => c.dayPlanId.equals(dayPlanId))).get();
  }

  Future<List<ProcrastinationEventRow>> getProcrastinationEventsForDay(String dayPlanId) {
    return (select(procrastinationEvents)
          ..where((ProcrastinationEvents e) => e.dayPlanId.equals(dayPlanId)))
        .get();
  }

  Future<List<ProcrastinationCycleRow>> getProcrastinationCyclesForDay(String dayPlanId) {
    return (select(procrastinationCycles)
          ..where((ProcrastinationCycles c) => c.dayPlanId.equals(dayPlanId)))
        .get();
  }

  // ---- Goal/requirement-scoped data (goal/requirement reports) ----

  Future<List<WorkEntryRow>> getWorkEntriesForGoal(String goalId) {
    return (select(workEntries)..where((WorkEntries w) => w.goalId.equals(goalId))).get();
  }

  Future<List<WorkEntryRow>> getWorkEntriesForRequirement(String requirementId) {
    return (select(workEntries)..where((WorkEntries w) => w.requirementId.equals(requirementId))).get();
  }

  Future<List<CravingEventRow>> getCravingEventsForGoal(String goalId) {
    return (select(cravingEvents)..where((CravingEvents e) => e.goalId.equals(goalId))).get();
  }

  Future<List<CravingEventRow>> getCravingEventsForRequirement(String requirementId) {
    return (select(cravingEvents)..where((CravingEvents e) => e.requirementId.equals(requirementId))).get();
  }

  Future<List<CravingCycleRow>> getCravingCyclesForGoal(String goalId) {
    return (select(cravingCycles)..where((CravingCycles c) => c.goalId.equals(goalId))).get();
  }

  Future<List<CravingCycleRow>> getCravingCyclesForRequirement(String requirementId) {
    return (select(cravingCycles)..where((CravingCycles c) => c.requirementId.equals(requirementId))).get();
  }

  Future<List<ProcrastinationEventRow>> getProcrastinationEventsForGoal(String goalId) {
    return (select(procrastinationEvents)..where((ProcrastinationEvents e) => e.goalId.equals(goalId))).get();
  }

  Future<List<ProcrastinationEventRow>> getProcrastinationEventsForRequirement(String requirementId) {
    return (select(procrastinationEvents)
          ..where((ProcrastinationEvents e) => e.requirementId.equals(requirementId)))
        .get();
  }

  Future<List<ProcrastinationCycleRow>> getProcrastinationCyclesForGoal(String goalId) {
    return (select(procrastinationCycles)..where((ProcrastinationCycles c) => c.goalId.equals(goalId))).get();
  }

  Future<List<ProcrastinationCycleRow>> getProcrastinationCyclesForRequirement(String requirementId) {
    return (select(procrastinationCycles)
          ..where((ProcrastinationCycles c) => c.requirementId.equals(requirementId)))
        .get();
  }

  // ---- Cycle-group-scoped data (cycle group report) ----

  Future<List<CravingCycleRow>> getCravingCyclesForCycleGroup(String cycleGroupId) {
    return (select(cravingCycles)..where((CravingCycles c) => c.cycleGroupId.equals(cycleGroupId))).get();
  }

  Future<List<ProcrastinationCycleRow>> getProcrastinationCyclesForCycleGroup(String cycleGroupId) {
    return (select(procrastinationCycles)
          ..where((ProcrastinationCycles c) => c.cycleGroupId.equals(cycleGroupId)))
        .get();
  }

  // ---- Date-range-scoped data (weekly/monthly/yearly/custom reports) ----

  Future<List<DayPlanRow>> getDayPlansInRange(DateTime start, DateTime endExclusive) {
    return (select(dayPlans)
          ..where((DayPlans d) => d.localDate.isBiggerOrEqualValue(start) & d.localDate.isSmallerThanValue(endExclusive))
          ..orderBy(<OrderClauseGenerator<DayPlans>>[(DayPlans d) => OrderingTerm.asc(d.localDate)]))
        .get();
  }

  Future<List<CravingEventRow>> getCravingEventsInRange(DateTime start, DateTime endExclusive) {
    return (select(cravingEvents)
          ..where((CravingEvents e) =>
              e.occurredAt.isBiggerOrEqualValue(start) & e.occurredAt.isSmallerThanValue(endExclusive)))
        .get();
  }

  Future<List<ProcrastinationEventRow>> getProcrastinationEventsInRange(DateTime start, DateTime endExclusive) {
    return (select(procrastinationEvents)
          ..where((ProcrastinationEvents e) =>
              e.startedAt.isBiggerOrEqualValue(start) & e.startedAt.isSmallerThanValue(endExclusive)))
        .get();
  }
}
