/// Use case: update a day commitment (status + optional result note).
/// Used both for quick inline updates and during end-of-day review (plan
/// section 7.6, "End-of-day flow").
library;

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../entities/day_commitment.dart';
import '../repositories/day_planning_repository.dart';

class UpdateDayCommitmentUseCase {
  const UpdateDayCommitmentUseCase(this._repository);

  final DayPlanningRepository _repository;

  Future<Result<DayCommitment>> call(
    DayCommitment commitment, {
    CommitmentStatus? status,
    String? resultNote,
  }) async {
    final DayCommitment updated = commitment.copyWith(
      status: status ?? commitment.status,
      resultNote: resultNote ?? commitment.resultNote,
      updatedAt: DateTime.now().toUtc(),
    );

    try {
      await _repository.updateDayCommitment(updated);
      return Success<DayCommitment>(updated);
    } catch (e) {
      return Failure<DayCommitment>(DatabaseFailure('Failed to update commitment: $e'));
    }
  }
}
