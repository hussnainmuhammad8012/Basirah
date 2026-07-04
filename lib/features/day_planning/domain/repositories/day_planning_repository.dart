/// Repository contract for day planning: day plans, their targets,
/// commitments, and work entries.
library;

import '../entities/day_commitment.dart';
import '../entities/day_plan.dart';
import '../entities/day_target.dart';
import '../entities/work_entry.dart';

abstract class DayPlanningRepository {
  Stream<DayPlan?> watchDayPlanById(String id);

  Future<DayPlan?> getDayPlanById(String id);

  /// Returns the (most recent) day plan for [localDate], if one exists.
  Future<DayPlan?> getDayPlanForDate(DateTime localDate);

  Stream<DayPlan?> watchDayPlanForDate(DateTime localDate);

  /// Most recent completed day plan strictly before [localDate], used for
  /// the "next-day reminder" (plan section 7.6).
  Future<DayPlan?> getLatestCompletedDayPlanBefore(DateTime localDate);

  Future<void> createDayPlan(
    DayPlan dayPlan, {
    required List<DayTarget> targets,
    required List<DayCommitment> commitments,
  });

  Future<void> updateDayPlan(DayPlan dayPlan);

  Stream<List<DayTarget>> watchTargetsForDay(String dayPlanId);

  Future<DayTarget?> getTargetForOwner(
    String dayPlanId, {
    String? goalId,
    String? requirementId,
  });

  Future<void> updateDayTarget(DayTarget target);

  Stream<List<DayCommitment>> watchCommitmentsForDay(String dayPlanId);

  Future<void> updateDayCommitment(DayCommitment commitment);

  Stream<List<WorkEntry>> watchWorkEntriesForDay(String dayPlanId);

  Future<void> addWorkEntry(WorkEntry entry);
}
