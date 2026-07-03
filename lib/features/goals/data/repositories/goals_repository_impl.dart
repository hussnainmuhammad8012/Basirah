/// Drift-backed implementation of [GoalsRepository].
library;

import '../../../../core/database/daos/goals_dao.dart';
import '../../domain/entities/goal.dart';
import '../../domain/repositories/goals_repository.dart';
import '../mappers/goal_mapper.dart';

class GoalsRepositoryImpl implements GoalsRepository {
  const GoalsRepositoryImpl(this._dao);

  final GoalsDao _dao;

  @override
  Stream<List<Goal>> watchAllGoals() {
    return _dao.watchAllGoals().map(
          (rows) => rows.map(GoalMapper.fromRow).toList(growable: false),
        );
  }

  @override
  Stream<Goal?> watchGoalById(String id) {
    return _dao.watchGoalById(id).map((row) => row == null ? null : GoalMapper.fromRow(row));
  }

  @override
  Future<Goal?> getGoalById(String id) async {
    final row = await _dao.getGoalById(id);
    return row == null ? null : GoalMapper.fromRow(row);
  }

  @override
  Future<void> createGoal(Goal goal) {
    return _dao.insertGoal(GoalMapper.toCompanion(goal));
  }

  @override
  Future<void> updateGoal(Goal goal) {
    return _dao.updateGoal(GoalMapper.toCompanion(goal));
  }

  @override
  Future<void> deleteGoal(String id) {
    return _dao.softDeleteGoal(id, DateTime.now().toUtc());
  }
}
