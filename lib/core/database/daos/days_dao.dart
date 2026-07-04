/// Data access object for day planning: `day_plans`, `day_targets`,
/// `day_commitments`, and `work_entries`.
///
/// One DAO covers all four tables because they are always read/written
/// together as a single "day" aggregate (plan section 7.6). `day_targets`
/// and `day_commitments` cascade-delete with their parent `day_plans` row;
/// see docs/local/module_docs/database.md for the full rationale.
library;

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/day_tables.dart';

part 'days_dao.g.dart';

@DriftAccessor(tables: <Type>[DayPlans, DayTargets, DayCommitments, WorkEntries])
class DaysDao extends DatabaseAccessor<AppDatabase> with _$DaysDaoMixin {
  DaysDao(super.db);

  // ---- Day plans ----

  Stream<DayPlanRow?> watchDayPlanById(String id) {
    return (select(dayPlans)..where((DayPlans d) => d.id.equals(id))).watchSingleOrNull();
  }

  Future<DayPlanRow?> getDayPlanById(String id) {
    return (select(dayPlans)..where((DayPlans d) => d.id.equals(id))).getSingleOrNull();
  }

  /// Finds the (most recent) day plan for a given local calendar date, if
  /// one exists. Used to avoid creating duplicate plans for the same day
  /// and to resume an already-started day.
  Future<DayPlanRow?> getDayPlanForDate(DateTime localDate) {
    return (select(dayPlans)
          ..where((DayPlans d) => d.localDate.equals(localDate))
          ..orderBy(<OrderClauseGenerator<DayPlans>>[
            (DayPlans d) => OrderingTerm.desc(d.createdAt),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Stream<DayPlanRow?> watchDayPlanForDate(DateTime localDate) {
    return (select(dayPlans)
          ..where((DayPlans d) => d.localDate.equals(localDate))
          ..orderBy(<OrderClauseGenerator<DayPlans>>[
            (DayPlans d) => OrderingTerm.desc(d.createdAt),
          ])
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Finds the most recent completed day plan strictly before [localDate].
  /// Used for the "next-day reminder" (plan section 7.6).
  Future<DayPlanRow?> getLatestCompletedDayPlanBefore(DateTime localDate) {
    return (select(dayPlans)
          ..where((DayPlans d) =>
              d.localDate.isSmallerThanValue(localDate) &
              d.status.equals(DayStatusValues.completed))
          ..orderBy(<OrderClauseGenerator<DayPlans>>[
            (DayPlans d) => OrderingTerm.desc(d.localDate),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  /// All day plans, most recent first, used by the Reports module's day
  /// picker (plan section 7.12, "Daily report").
  Stream<List<DayPlanRow>> watchAllDayPlans({int limit = 90}) {
    return (select(dayPlans)
          ..orderBy(<OrderClauseGenerator<DayPlans>>[(DayPlans d) => OrderingTerm.desc(d.localDate)])
          ..limit(limit))
        .watch();
  }

  Future<void> insertDayPlan(DayPlansCompanion entry) => into(dayPlans).insert(entry);

  Future<bool> updateDayPlan(DayPlansCompanion entry) => update(dayPlans).replace(entry);

  // ---- Day targets ----

  Stream<List<DayTargetRow>> watchTargetsForDay(String dayPlanId) {
    return (select(dayTargets)..where((DayTargets t) => t.dayPlanId.equals(dayPlanId))).watch();
  }

  Future<DayTargetRow?> getTargetForDayAndOwner(
    String dayPlanId, {
    String? goalId,
    String? requirementId,
  }) {
    return (select(dayTargets)
          ..where((DayTargets t) =>
              t.dayPlanId.equals(dayPlanId) &
              (goalId != null ? t.goalId.equals(goalId) : t.goalId.isNull()) &
              (requirementId != null
                  ? t.requirementId.equals(requirementId)
                  : t.requirementId.isNull())))
        .getSingleOrNull();
  }

  Future<void> insertDayTarget(DayTargetsCompanion entry) => into(dayTargets).insert(entry);

  Future<bool> updateDayTarget(DayTargetsCompanion entry) => update(dayTargets).replace(entry);

  // ---- Day commitments ----

  Stream<List<DayCommitmentRow>> watchCommitmentsForDay(String dayPlanId) {
    return (select(dayCommitments)
          ..where((DayCommitments c) => c.dayPlanId.equals(dayPlanId))
          ..orderBy(<OrderClauseGenerator<DayCommitments>>[
            (DayCommitments c) => OrderingTerm.asc(c.sortOrder),
          ]))
        .watch();
  }

  Future<void> insertDayCommitment(DayCommitmentsCompanion entry) =>
      into(dayCommitments).insert(entry);

  Future<bool> updateDayCommitment(DayCommitmentsCompanion entry) =>
      update(dayCommitments).replace(entry);

  // ---- Work entries ----

  Stream<List<WorkEntryRow>> watchWorkEntriesForDay(String dayPlanId) {
    return (select(workEntries)
          ..where((WorkEntries w) => w.dayPlanId.equals(dayPlanId))
          ..orderBy(<OrderClauseGenerator<WorkEntries>>[
            (WorkEntries w) => OrderingTerm.desc(w.createdAt),
          ]))
        .watch();
  }

  Future<void> insertWorkEntry(WorkEntriesCompanion entry) => into(workEntries).insert(entry);
}
