/// Use case: log a work entry for a day, and roll it up into the matching
/// day target's running total (plan section 7.6, "Work entries").
library;

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/id_generator.dart';
import '../entities/day_target.dart';
import '../entities/work_entry.dart';
import '../repositories/day_planning_repository.dart';

class LogWorkEntryUseCase {
  const LogWorkEntryUseCase(this._repository);

  final DayPlanningRepository _repository;

  Future<Result<WorkEntry>> call({
    required String dayPlanId,
    String? goalId,
    String? requirementId,
    DateTime? startedAt,
    DateTime? endedAt,
    required int workedMinutes,
    int? qualityRating,
    String? whatWorkedOn,
    String? covered,
    String? left,
    String? note,
  }) async {
    if (workedMinutes <= 0) {
      return const Failure<WorkEntry>(
        ValidationFailure('Worked minutes must be greater than zero.'),
      );
    }
    if (qualityRating != null && (qualityRating < 1 || qualityRating > 10)) {
      return const Failure<WorkEntry>(
        ValidationFailure('Quality rating must be between 1 and 10.'),
      );
    }

    final DateTime now = DateTime.now().toUtc();
    final WorkEntry entry = WorkEntry(
      id: IdGenerator.newId(),
      dayPlanId: dayPlanId,
      goalId: goalId,
      requirementId: requirementId,
      startedAt: startedAt,
      endedAt: endedAt,
      workedMinutes: workedMinutes,
      qualityRating: qualityRating,
      whatWorkedOn: whatWorkedOn,
      covered: covered,
      left: left,
      note: note,
      createdAt: now,
      updatedAt: now,
    );

    try {
      await _repository.addWorkEntry(entry);

      final DayTarget? target = await _repository.getTargetForOwner(
        dayPlanId,
        goalId: goalId,
        requirementId: requirementId,
      );
      if (target != null) {
        final int updatedMinutes = (target.actualMinutes ?? 0) + workedMinutes;
        await _repository.updateDayTarget(
          target.copyWith(
            actualMinutes: updatedMinutes,
            qualityRating: qualityRating ?? target.qualityRating,
            covered: covered ?? target.covered,
            left: left ?? target.left,
            status: DayTargetStatus.inProgress,
            updatedAt: now,
          ),
        );
      }

      return Success<WorkEntry>(entry);
    } catch (e) {
      return Failure<WorkEntry>(DatabaseFailure('Failed to log work entry: $e'));
    }
  }
}
