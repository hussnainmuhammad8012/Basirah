/// Use case: start a new day plan (plan section 7.6, "Day start flow").
///
/// If a day plan already exists for the given local date, it is returned
/// as-is instead of creating a duplicate (a day can only be started once).
library;

import '../../../day_to_day_tasks/domain/entities/day_to_day_task.dart';
import '../../../day_to_day_tasks/domain/entities/day_to_day_task_assignment.dart';
import '../../../day_to_day_tasks/domain/repositories/day_to_day_tasks_repository.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/utils/id_generator.dart';
import '../entities/day_commitment.dart';
import '../entities/day_plan.dart';
import '../entities/day_target.dart';
import '../repositories/day_planning_repository.dart';

/// One goal or requirement selected to be worked on during the day.
class TargetSelection {
  const TargetSelection({this.goalId, this.requirementId, this.plannedMinutes});

  final String? goalId;
  final String? requirementId;
  final int? plannedMinutes;
}

/// A draft for one of the day's must-do commitments.
class CommitmentDraft {
  const CommitmentDraft({
    required this.title,
    this.details,
    this.linkedGoalId,
    this.linkedRequirementId,
  });

  final String title;
  final String? details;
  final String? linkedGoalId;
  final String? linkedRequirementId;
}

class StartDayUseCase {
  const StartDayUseCase(this._repository, this._dayToDayTasksRepository);

  final DayPlanningRepository _repository;
  final DayToDayTasksRepository _dayToDayTasksRepository;

  Future<Result<DayPlan>> call({
    required DateTime localDate,
    required DayType dayType,
    required List<TargetSelection> targets,
    required List<CommitmentDraft> commitments,
    List<DayToDayTask> dayToDayTasks = const <DayToDayTask>[],
  }) async {
    final DateTime normalizedDate = DateTimeUtils.localDateOnly(localDate);

    if (targets.isEmpty) {
      return const Failure<DayPlan>(
        ValidationFailure('Select at least one goal or requirement for the day.'),
      );
    }
    final List<CommitmentDraft> validCommitments =
        commitments.where((CommitmentDraft c) => c.title.trim().isNotEmpty).toList();
    if (validCommitments.isEmpty) {
      return const Failure<DayPlan>(
        ValidationFailure('Add at least one must-do commitment for the day.'),
      );
    }

    try {
      final DayPlan? existing = await _repository.getDayPlanForDate(normalizedDate);
      if (existing != null) {
        return Success<DayPlan>(existing);
      }

      final DateTime now = DateTime.now().toUtc();
      final DayPlan dayPlan = DayPlan(
        id: IdGenerator.newId(),
        localDate: normalizedDate,
        dayType: dayType,
        status: DayStatus.active,
        plannedStartAt: now,
        createdAt: now,
        updatedAt: now,
      );

      final List<DayTarget> dayTargets = targets
          .map((TargetSelection t) => DayTarget(
                id: IdGenerator.newId(),
                dayPlanId: dayPlan.id,
                goalId: t.goalId,
                requirementId: t.requirementId,
                plannedMinutes: t.plannedMinutes,
                createdAt: now,
                updatedAt: now,
              ))
          .toList();

      int sortOrder = 0;
      final List<DayCommitment> dayCommitments = validCommitments
          .map((CommitmentDraft c) => DayCommitment(
                id: IdGenerator.newId(),
                dayPlanId: dayPlan.id,
                title: c.title.trim(),
                details: c.details,
                linkedGoalId: c.linkedGoalId,
                linkedRequirementId: c.linkedRequirementId,
                sortOrder: sortOrder++,
                createdAt: now,
                updatedAt: now,
              ))
          .toList();

      final List<DayToDayTaskAssignment> dailyTasks = dayToDayTasks
          .map((DayToDayTask t) => DayToDayTaskAssignment(
                id: IdGenerator.newId(),
                dayPlanId: dayPlan.id,
                taskId: t.id,
                title: t.title,
                status: DayToDayTaskStatus.pending,
                createdAt: now,
                updatedAt: now,
              ))
          .toList();

      await _repository.createDayPlan(
        dayPlan,
        targets: dayTargets,
        commitments: dayCommitments,
      );

      for (final DayToDayTaskAssignment assignment in dailyTasks) {
        await _dayToDayTasksRepository.createAssignment(assignment);
      }

      return Success<DayPlan>(dayPlan);
    } catch (e) {
      return Failure<DayPlan>(DatabaseFailure('Failed to start day: $e'));
    }
  }
}
