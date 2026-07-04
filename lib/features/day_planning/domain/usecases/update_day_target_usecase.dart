/// Use case: update a day target's final numbers during end-of-day review
/// (plan section 7.6, "End-of-day flow": "actual worked time, quality
/// score, progress note").
library;

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../entities/day_target.dart';
import '../repositories/day_planning_repository.dart';

class UpdateDayTargetUseCase {
  const UpdateDayTargetUseCase(this._repository);

  final DayPlanningRepository _repository;

  Future<Result<DayTarget>> call(
    DayTarget target, {
    int? actualMinutes,
    int? qualityRating,
    String? note,
    DayTargetStatus? status,
  }) async {
    if (qualityRating != null && (qualityRating < 1 || qualityRating > 10)) {
      return const Failure<DayTarget>(
        ValidationFailure('Quality rating must be between 1 and 10.'),
      );
    }

    final DayTarget updated = target.copyWith(
      actualMinutes: actualMinutes ?? target.actualMinutes,
      qualityRating: qualityRating ?? target.qualityRating,
      note: note ?? target.note,
      status: status ?? target.status,
      updatedAt: DateTime.now().toUtc(),
    );

    try {
      await _repository.updateDayTarget(updated);
      return Success<DayTarget>(updated);
    } catch (e) {
      return Failure<DayTarget>(DatabaseFailure('Failed to update day target: $e'));
    }
  }
}
