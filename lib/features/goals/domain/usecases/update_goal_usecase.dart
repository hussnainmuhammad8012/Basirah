/// Use case: update an existing goal.
library;

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

class UpdateGoalUseCase {
  const UpdateGoalUseCase(this._repository);

  final GoalsRepository _repository;

  Future<Result<Goal>> call(Goal goal) async {
    if (goal.title.trim().isEmpty) {
      return const Failure<Goal>(ValidationFailure('Goal title cannot be empty.'));
    }

    final Goal updated = goal.copyWith(updatedAt: DateTime.now().toUtc());

    try {
      await _repository.updateGoal(updated);
      return Success<Goal>(updated);
    } catch (e) {
      return Failure<Goal>(DatabaseFailure('Failed to update goal: $e'));
    }
  }
}
