/// Unit tests for [CalculateGoalProgressUseCase] (plan section 18).
library;

import 'package:basirah/features/goals/domain/entities/goal.dart';
import 'package:basirah/features/goals/domain/usecases/calculate_goal_progress_usecase.dart';
import 'package:basirah/features/requirements/domain/entities/requirement.dart';
import 'package:flutter_test/flutter_test.dart';

Goal _goal({DateTime? start, DateTime? end, GoalStatus status = GoalStatus.active}) {
  final DateTime now = DateTime.now();
  return Goal(
    id: 'g1',
    title: 'Test goal',
    createdAt: now,
    updatedAt: now,
    expectedStartAt: start,
    expectedEndAt: end,
    status: status,
  );
}

Requirement _requirement(String id, RequirementStatus status) {
  final DateTime now = DateTime.now();
  return Requirement(id: id, title: id, status: status, createdAt: now, updatedAt: now);
}

void main() {
  final CalculateGoalProgressUseCase useCase = const CalculateGoalProgressUseCase();

  test('returns notEnoughData when there are no requirements', () {
    final result = useCase(goal: _goal(), requirements: const <Requirement>[]);
    expect(result.likelihood, GoalLikelihoodLabel.notEnoughData);
    expect(result.completionPercent, 0);
  });

  test('computes completion percent from completed requirements', () {
    final result = useCase(
      goal: _goal(),
      requirements: <Requirement>[
        _requirement('r1', RequirementStatus.completed),
        _requirement('r2', RequirementStatus.notStarted),
        _requirement('r3', RequirementStatus.completedLate),
        _requirement('r4', RequirementStatus.active),
      ],
    );

    expect(result.completedRequirements, 2);
    expect(result.totalRequirements, 4);
    expect(result.completionPercent, 50);
  });

  test('marks a completed goal as onTrack regardless of schedule', () {
    final result = useCase(
      goal: _goal(status: GoalStatus.completed),
      requirements: <Requirement>[_requirement('r1', RequirementStatus.completed)],
    );
    expect(result.likelihood, GoalLikelihoodLabel.onTrack);
  });

  test('flags an overdue, incomplete goal as needsReplanning', () {
    final result = useCase(
      goal: _goal(
        start: DateTime.now().subtract(const Duration(days: 30)),
        end: DateTime.now().subtract(const Duration(days: 1)),
      ),
      requirements: <Requirement>[
        _requirement('r1', RequirementStatus.notStarted),
        _requirement('r2', RequirementStatus.active),
      ],
    );
    expect(result.likelihood, GoalLikelihoodLabel.needsReplanning);
  });
}
