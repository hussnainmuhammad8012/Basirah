/// Drift-backed implementation of [DayPlanningRepository].
library;

import '../../../../core/database/daos/days_dao.dart';
import '../../domain/entities/day_commitment.dart';
import '../../domain/entities/day_plan.dart';
import '../../domain/entities/day_target.dart';
import '../../domain/entities/work_entry.dart';
import '../../domain/repositories/day_planning_repository.dart';
import '../mappers/day_commitment_mapper.dart';
import '../mappers/day_plan_mapper.dart';
import '../mappers/day_target_mapper.dart';
import '../mappers/work_entry_mapper.dart';

class DayPlanningRepositoryImpl implements DayPlanningRepository {
  const DayPlanningRepositoryImpl(this._dao);

  final DaysDao _dao;

  @override
  Stream<DayPlan?> watchDayPlanById(String id) {
    return _dao.watchDayPlanById(id).map((row) => row == null ? null : DayPlanMapper.fromRow(row));
  }

  @override
  Future<DayPlan?> getDayPlanById(String id) async {
    final row = await _dao.getDayPlanById(id);
    return row == null ? null : DayPlanMapper.fromRow(row);
  }

  @override
  Future<DayPlan?> getDayPlanForDate(DateTime localDate) async {
    final row = await _dao.getDayPlanForDate(localDate);
    return row == null ? null : DayPlanMapper.fromRow(row);
  }

  @override
  Stream<DayPlan?> watchDayPlanForDate(DateTime localDate) {
    return _dao
        .watchDayPlanForDate(localDate)
        .map((row) => row == null ? null : DayPlanMapper.fromRow(row));
  }

  @override
  Future<DayPlan?> getLatestCompletedDayPlanBefore(DateTime localDate) async {
    final row = await _dao.getLatestCompletedDayPlanBefore(localDate);
    return row == null ? null : DayPlanMapper.fromRow(row);
  }

  @override
  Future<void> createDayPlan(
    DayPlan dayPlan, {
    required List<DayTarget> targets,
    required List<DayCommitment> commitments,
  }) async {
    await _dao.insertDayPlan(DayPlanMapper.toCompanion(dayPlan));
    for (final DayTarget target in targets) {
      await _dao.insertDayTarget(DayTargetMapper.toCompanion(target));
    }
    for (final DayCommitment commitment in commitments) {
      await _dao.insertDayCommitment(DayCommitmentMapper.toCompanion(commitment));
    }
  }

  @override
  Future<void> updateDayPlan(DayPlan dayPlan) {
    return _dao.updateDayPlan(DayPlanMapper.toCompanion(dayPlan));
  }

  @override
  Stream<List<DayTarget>> watchTargetsForDay(String dayPlanId) {
    return _dao
        .watchTargetsForDay(dayPlanId)
        .map((rows) => rows.map(DayTargetMapper.fromRow).toList(growable: false));
  }

  @override
  Future<DayTarget?> getTargetForOwner(
    String dayPlanId, {
    String? goalId,
    String? requirementId,
  }) async {
    final row = await _dao.getTargetForDayAndOwner(
      dayPlanId,
      goalId: goalId,
      requirementId: requirementId,
    );
    return row == null ? null : DayTargetMapper.fromRow(row);
  }

  @override
  Future<void> updateDayTarget(DayTarget target) {
    return _dao.updateDayTarget(DayTargetMapper.toCompanion(target));
  }

  @override
  Stream<List<DayCommitment>> watchCommitmentsForDay(String dayPlanId) {
    return _dao
        .watchCommitmentsForDay(dayPlanId)
        .map((rows) => rows.map(DayCommitmentMapper.fromRow).toList(growable: false));
  }

  @override
  Future<void> updateDayCommitment(DayCommitment commitment) {
    return _dao.updateDayCommitment(DayCommitmentMapper.toCompanion(commitment));
  }

  @override
  Stream<List<WorkEntry>> watchWorkEntriesForDay(String dayPlanId) {
    return _dao
        .watchWorkEntriesForDay(dayPlanId)
        .map((rows) => rows.map(WorkEntryMapper.fromRow).toList(growable: false));
  }

  @override
  Future<void> addWorkEntry(WorkEntry entry) {
    return _dao.insertWorkEntry(WorkEntryMapper.toCompanion(entry));
  }
}
