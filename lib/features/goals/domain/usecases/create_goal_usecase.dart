/// Use case: create a new goal.
///
/// Validates minimal required input and generates the id/timestamps so
/// controllers do not need to know about `IdGenerator`/clock details.
library;

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/id_generator.dart';
import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

class CreateGoalUseCase {
  const CreateGoalUseCase(this._repository);

  final GoalsRepository _repository;

  Future<Result<Goal>> call({
    required String title,
    String? description,
    String? why,
    String? fulfillmentPlan,
    DateTime? expectedStartAt,
    DateTime? expectedEndAt,
    double? minimumHoursValue,
    MinimumHoursPeriod? minimumHoursPeriod,
    int activeDaysMask = 127,
    GoalProgressStrategy progressStrategy = GoalProgressStrategy.basedOnRequirements,
    GoalStatus status = GoalStatus.draft,
  }) async {
    if (title.trim().isEmpty) {
      return const Failure<Goal>(ValidationFailure('Goal title cannot be empty.'));
    }

    final DateTime now = DateTime.now().toUtc();
    final Goal goal = Goal(
      id: IdGenerator.newId(),
      title: title.trim(),
      description: description,
      why: why,
      fulfillmentPlan: fulfillmentPlan,
      createdAt: now,
      updatedAt: now,
      expectedStartAt: expectedStartAt,
      expectedEndAt: expectedEndAt,
      minimumHoursValue: minimumHoursValue,
      minimumHoursPeriod: minimumHoursPeriod,
      activeDaysMask: activeDaysMask,
      status: status,
      progressStrategy: progressStrategy,
    );

    try {
      await _repository.createGoal(goal);
      return Success<Goal>(goal);
    } catch (e) {
      return Failure<Goal>(DatabaseFailure('Failed to create goal: $e'));
    }
  }
}
