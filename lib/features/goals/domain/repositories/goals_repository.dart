/// Repository contract for goals.
///
/// Presentation controllers and use cases depend on this abstraction, not
/// on Drift directly (plan section 5.2, dependency direction).
library;

import '../entities/goal.dart';

abstract class GoalsRepository {
  Stream<List<Goal>> watchAllGoals();

  Stream<Goal?> watchGoalById(String id);

  Future<Goal?> getGoalById(String id);

  Future<void> createGoal(Goal goal);

  Future<void> updateGoal(Goal goal);

  /// Soft-deletes the goal (sets `deletedAt`); historical logs linked to
  /// it are preserved (plan section 8.2).
  Future<void> deleteGoal(String id);
}
