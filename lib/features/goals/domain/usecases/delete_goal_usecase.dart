/// Use case: soft-delete a goal.
library;

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../repositories/goals_repository.dart';

class DeleteGoalUseCase {
  const DeleteGoalUseCase(this._repository);

  final GoalsRepository _repository;

  Future<Result<void>> call(String goalId) async {
    try {
      await _repository.deleteGoal(goalId);
      return const Success<void>(null);
    } catch (e) {
      return Failure<void>(DatabaseFailure('Failed to delete goal: $e'));
    }
  }
}
