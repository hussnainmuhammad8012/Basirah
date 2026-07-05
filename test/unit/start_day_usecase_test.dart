/// Unit tests for [StartDayUseCase] (plan section 18, "Unit tests":
/// "day plan creation").
library;

import 'package:basirah/features/day_planning/domain/entities/day_commitment.dart';
import 'package:basirah/features/day_planning/domain/entities/day_plan.dart';
import 'package:basirah/features/day_planning/domain/entities/day_target.dart';
import 'package:basirah/features/day_planning/domain/entities/work_entry.dart';
import 'package:basirah/features/day_planning/domain/repositories/day_planning_repository.dart';
import 'package:basirah/features/day_planning/domain/usecases/start_day_usecase.dart';
import 'package:basirah/features/day_to_day_tasks/domain/entities/day_to_day_task.dart';
import 'package:basirah/features/day_to_day_tasks/domain/entities/day_to_day_task_assignment.dart';
import 'package:basirah/features/day_to_day_tasks/domain/repositories/day_to_day_tasks_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryDayPlanningRepository implements DayPlanningRepository {
  final Map<String, DayPlan> _dayPlans = <String, DayPlan>{};
  final Map<String, List<DayTarget>> _targets = <String, List<DayTarget>>{};
  final Map<String, List<DayCommitment>> _commitments = <String, List<DayCommitment>>{};

  @override
  Future<void> createDayPlan(
    DayPlan dayPlan, {
    required List<DayTarget> targets,
    required List<DayCommitment> commitments,
  }) async {
    _dayPlans[dayPlan.id] = dayPlan;
    _targets[dayPlan.id] = targets;
    _commitments[dayPlan.id] = commitments;
  }

  @override
  Future<DayPlan?> getDayPlanForDate(DateTime localDate) async {
    for (final DayPlan plan in _dayPlans.values) {
      if (plan.localDate == localDate) {
        return plan;
      }
    }
    return null;
  }

  @override
  Future<DayPlan?> getDayPlanById(String id) async => _dayPlans[id];

  @override
  Future<DayPlan?> getLatestCompletedDayPlanBefore(DateTime localDate) async => null;

  @override
  Stream<DayPlan?> watchDayPlanById(String id) => Stream<DayPlan?>.value(_dayPlans[id]);

  @override
  Stream<DayPlan?> watchDayPlanForDate(DateTime localDate) => Stream<DayPlan?>.value(null);

  @override
  Future<void> updateDayPlan(DayPlan dayPlan) async => _dayPlans[dayPlan.id] = dayPlan;

  @override
  Stream<List<DayTarget>> watchTargetsForDay(String dayPlanId) =>
      Stream<List<DayTarget>>.value(_targets[dayPlanId] ?? const <DayTarget>[]);

  @override
  Future<DayTarget?> getTargetForOwner(String dayPlanId, {String? goalId, String? requirementId}) async {
    final Iterable<DayTarget> matches = (_targets[dayPlanId] ?? const <DayTarget>[])
        .where((t) => t.goalId == goalId && t.requirementId == requirementId);
    return matches.isEmpty ? null : matches.first;
  }

  @override
  Future<void> updateDayTarget(DayTarget target) async {}

  @override
  Stream<List<DayCommitment>> watchCommitmentsForDay(String dayPlanId) =>
      Stream<List<DayCommitment>>.value(_commitments[dayPlanId] ?? const <DayCommitment>[]);

  @override
  Future<void> updateDayCommitment(DayCommitment commitment) async {}

  @override
  Stream<List<WorkEntry>> watchWorkEntriesForDay(String dayPlanId) =>
      Stream<List<WorkEntry>>.value(const <WorkEntry>[]);

  @override
  Future<void> addWorkEntry(WorkEntry entry) async {}
}

class _FakeDayToDayTasksRepository implements DayToDayTasksRepository {
  final List<DayToDayTaskAssignment> assignments = <DayToDayTaskAssignment>[];

  @override
  Future<void> createAssignment(DayToDayTaskAssignment assignment) async {
    assignments.add(assignment);
  }

  @override
  Future<void> createTask(DayToDayTask task) async {}
  @override
  Future<List<DayToDayTask>> getActiveTasks() async => const <DayToDayTask>[];
  @override
  Future<List<DayToDayTaskAssignment>> getAssignmentsForDay(String dayPlanId) async => const <DayToDayTaskAssignment>[];
  @override
  Future<DayToDayTask?> getTaskById(String id) async => null;
  @override
  Future<void> softDeleteTask(String id, DateTime deletedAt) async {}
  @override
  Future<void> updateAssignment(DayToDayTaskAssignment assignment) async {}
  @override
  Future<void> updateTask(DayToDayTask task) async {}
  @override
  Stream<List<DayToDayTask>> watchActiveTasks() => Stream<List<DayToDayTask>>.value(const <DayToDayTask>[]);
  @override
  Stream<List<DayToDayTask>> watchAllTasks() => Stream<List<DayToDayTask>>.value(const <DayToDayTask>[]);
  @override
  Stream<List<DayToDayTaskAssignment>> watchAssignmentsForDay(String dayPlanId) =>
      Stream<List<DayToDayTaskAssignment>>.value(const <DayToDayTaskAssignment>[]);
  @override
  Stream<DayToDayTask?> watchTaskById(String id) => Stream<DayToDayTask?>.value(null);
}

void main() {
  late _InMemoryDayPlanningRepository repository;
  late _FakeDayToDayTasksRepository dayToDayTasksRepository;
  late StartDayUseCase useCase;

  setUp(() {
    repository = _InMemoryDayPlanningRepository();
    dayToDayTasksRepository = _FakeDayToDayTasksRepository();
    useCase = StartDayUseCase(repository, dayToDayTasksRepository);
  });

  test('rejects starting a day with no targets', () async {
    final result = await useCase(
      localDate: DateTime.now(),
      dayType: DayType.singleGoal,
      targets: const <TargetSelection>[],
      commitments: const <CommitmentDraft>[CommitmentDraft(title: 'Do the thing')],
    );
    expect(result.isFailure, isTrue);
  });

  test('rejects starting a day with no commitments', () async {
    final result = await useCase(
      localDate: DateTime.now(),
      dayType: DayType.singleGoal,
      targets: const <TargetSelection>[TargetSelection(goalId: 'g1')],
      commitments: const <CommitmentDraft>[],
    );
    expect(result.isFailure, isTrue);
  });

  test('creates a day plan with matching targets and commitments', () async {
    final result = await useCase(
      localDate: DateTime.now(),
      dayType: DayType.singleGoal,
      targets: const <TargetSelection>[TargetSelection(goalId: 'g1', plannedMinutes: 90)],
      commitments: const <CommitmentDraft>[
        CommitmentDraft(title: 'Write the report'),
        CommitmentDraft(title: 'Review requirements'),
      ],
    );

    expect(result.isSuccess, isTrue);
    final DayPlan dayPlan = result.when(success: (p) => p, failure: (_) => throw StateError('fail'));
    expect(dayPlan.status, DayStatus.active);
    expect(repository._targets[dayPlan.id], hasLength(1));
    expect(repository._commitments[dayPlan.id], hasLength(2));
  });

  test('starting a day twice for the same date returns the existing plan', () async {
    final DateTime date = DateTime(2030, 1, 1);
    final first = await useCase(
      localDate: date,
      dayType: DayType.singleGoal,
      targets: const <TargetSelection>[TargetSelection(goalId: 'g1')],
      commitments: const <CommitmentDraft>[CommitmentDraft(title: 'A')],
    );
    final second = await useCase(
      localDate: date,
      dayType: DayType.multiGoal,
      targets: const <TargetSelection>[TargetSelection(goalId: 'g2')],
      commitments: const <CommitmentDraft>[CommitmentDraft(title: 'B')],
    );

    final DayPlan firstPlan = first.when(success: (p) => p, failure: (_) => throw StateError('fail'));
    final DayPlan secondPlan = second.when(success: (p) => p, failure: (_) => throw StateError('fail'));
    expect(secondPlan.id, firstPlan.id);
  });
}
