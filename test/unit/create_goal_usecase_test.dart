/// Unit tests for [CreateGoalUseCase] (plan section 18, "Unit tests").
library;

import 'package:basirah/features/goals/domain/entities/goal.dart';
import 'package:basirah/features/goals/domain/repositories/goals_repository.dart';
import 'package:basirah/features/goals/domain/usecases/create_goal_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryGoalsRepository implements GoalsRepository {
  final Map<String, Goal> _goals = <String, Goal>{};

  @override
  Future<void> createGoal(Goal goal) async => _goals[goal.id] = goal;

  @override
  Future<void> updateGoal(Goal goal) async => _goals[goal.id] = goal;

  @override
  Future<void> deleteGoal(String id) async {
    final Goal? goal = _goals[id];
    if (goal != null) {
      _goals[id] = goal.copyWith(deletedAt: DateTime.now());
    }
  }

  @override
  Future<Goal?> getGoalById(String id) async => _goals[id];

  @override
  Stream<Goal?> watchGoalById(String id) => Stream<Goal?>.value(_goals[id]);

  @override
  Stream<List<Goal>> watchAllGoals() =>
      Stream<List<Goal>>.value(_goals.values.where((g) => g.deletedAt == null).toList());
}

void main() {
  late _InMemoryGoalsRepository repository;
  late CreateGoalUseCase useCase;

  setUp(() {
    repository = _InMemoryGoalsRepository();
    useCase = CreateGoalUseCase(repository);
  });

  test('rejects an empty title', () async {
    final result = await useCase(title: '   ');
    expect(result.isFailure, isTrue);
  });

  test('creates a goal with draft status by default and persists it', () async {
    final result = await useCase(title: 'Read 12 books this year');

    expect(result.isSuccess, isTrue);
    final Goal created = result.when(
      success: (Goal goal) => goal,
      failure: (_) => throw StateError('expected success'),
    );

    expect(created.title, 'Read 12 books this year');
    expect(created.status, GoalStatus.draft);
    expect(created.id, isNotEmpty);

    final Goal? stored = await repository.getGoalById(created.id);
    expect(stored, isNotNull);
  });
}
