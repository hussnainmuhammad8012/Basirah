import 'package:basirah/core/errors/result.dart';
import 'package:basirah/features/day_to_day_tasks/domain/entities/day_to_day_task.dart';
import 'package:basirah/features/day_to_day_tasks/domain/entities/day_to_day_task_assignment.dart';
import 'package:basirah/features/day_to_day_tasks/domain/repositories/day_to_day_tasks_repository.dart';
import 'package:basirah/features/day_to_day_tasks/domain/usecases/create_day_to_day_task_usecase.dart';
import 'package:basirah/features/day_to_day_tasks/domain/usecases/toggle_day_to_day_task_active_usecase.dart';
import 'package:basirah/features/day_to_day_tasks/domain/usecases/update_day_to_day_task_assignment_usecase.dart';
import 'package:basirah/features/day_to_day_tasks/domain/usecases/update_day_to_day_task_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeDayToDayTasksRepository implements DayToDayTasksRepository {
  final List<DayToDayTask> tasks = <DayToDayTask>[];
  final List<DayToDayTaskAssignment> assignments = <DayToDayTaskAssignment>[];

  @override
  Future<void> createTask(DayToDayTask task) async {
    tasks.add(task);
  }

  @override
  Future<void> updateTask(DayToDayTask task) async {
    final int idx = tasks.indexWhere((t) => t.id == task.id);
    if (idx != -1) {
      tasks[idx] = task;
    }
  }

  @override
  Future<void> createAssignment(DayToDayTaskAssignment assignment) async {
    assignments.add(assignment);
  }

  @override
  Future<void> updateAssignment(DayToDayTaskAssignment assignment) async {
    final int idx = assignments.indexWhere((a) => a.id == assignment.id);
    if (idx != -1) {
      assignments[idx] = assignment;
    }
  }

  @override
  Future<List<DayToDayTask>> getActiveTasks() async =>
      tasks.where((t) => t.isActive && t.deletedAt == null).toList();

  @override
  Future<DayToDayTask?> getTaskById(String id) async => tasks.firstWhere((t) => t.id == id);

  @override
  Future<List<DayToDayTaskAssignment>> getAssignmentsForDay(String dayPlanId) async =>
      assignments.where((a) => a.dayPlanId == dayPlanId).toList();

  @override
  Stream<List<DayToDayTask>> watchActiveTasks() =>
      Stream<List<DayToDayTask>>.value(tasks.where((t) => t.isActive && t.deletedAt == null).toList());

  @override
  Stream<List<DayToDayTask>> watchAllTasks() => Stream<List<DayToDayTask>>.value(tasks);

  @override
  Stream<List<DayToDayTaskAssignment>> watchAssignmentsForDay(String dayPlanId) =>
      Stream<List<DayToDayTaskAssignment>>.value(assignments.where((a) => a.dayPlanId == dayPlanId).toList());

  @override
  Stream<DayToDayTask?> watchTaskById(String id) =>
      Stream<DayToDayTask?>.value(tasks.firstWhere((t) => t.id == id));

  @override
  Future<void> softDeleteTask(String id, DateTime deletedAt) async {
    final int idx = tasks.indexWhere((t) => t.id == id);
    if (idx != -1) {
      tasks[idx] = tasks[idx].copyWith(deletedAt: deletedAt);
    }
  }
}

void main() {
  late FakeDayToDayTasksRepository repository;
  late CreateDayToDayTaskUseCase createUseCase;
  late UpdateDayToDayTaskUseCase updateUseCase;
  late ToggleDayToDayTaskActiveUseCase toggleUseCase;
  late UpdateDayToDayTaskAssignmentUseCase updateAssignmentUseCase;

  setUp(() {
    repository = FakeDayToDayTasksRepository();
    createUseCase = CreateDayToDayTaskUseCase(repository);
    updateUseCase = UpdateDayToDayTaskUseCase(repository);
    toggleUseCase = ToggleDayToDayTaskActiveUseCase(repository);
    updateAssignmentUseCase = UpdateDayToDayTaskAssignmentUseCase(repository);
  });

  group('CreateDayToDayTaskUseCase', () {
    test('creates and saves task when inputs are valid', () async {
      final result = await createUseCase(
        title: 'Morning stretch',
        description: '10 min of yoga',
        why: 'Stay flexible',
      );

      expect(result.isSuccess, isTrue);
      final task = (result as Success<DayToDayTask>).value;
      expect(task.title, 'Morning stretch');
      expect(task.description, '10 min of yoga');
      expect(task.why, 'Stay flexible');
      expect(task.isActive, isTrue);
      expect(repository.tasks, hasLength(1));
      expect(repository.tasks.single.title, 'Morning stretch');
    });

    test('returns failure when title is empty', () async {
      final result = await createUseCase(title: '  ');
      expect(result.isFailure, isTrue);
      expect(repository.tasks, isEmpty);
    });
  });

  group('ToggleDayToDayTaskActiveUseCase', () {
    test('toggles active status', () async {
      final task = DayToDayTask(
        id: 't-1',
        title: 'Drink water',
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      repository.tasks.add(task);

      final result = await toggleUseCase(task);
      expect(result.isSuccess, isTrue);
      final updated = (result as Success<DayToDayTask>).value;
      expect(updated.isActive, isFalse);
      expect(repository.tasks.single.isActive, isFalse);
    });
  });

  group('UpdateDayToDayTaskAssignmentUseCase', () {
    test('updates assignment status and justification', () async {
      final assignment = DayToDayTaskAssignment(
        id: 'a-1',
        dayPlanId: 'day-1',
        title: 'Gym workout',
        status: DayToDayTaskStatus.pending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      repository.assignments.add(assignment);

      final result = await updateAssignmentUseCase(
        assignment,
        status: DayToDayTaskStatus.skipped,
        justification: 'Felt tired today',
      );

      expect(result.isSuccess, isTrue);
      final updated = (result as Success<DayToDayTaskAssignment>).value;
      expect(updated.status, DayToDayTaskStatus.skipped);
      expect(updated.justification, 'Felt tired today');
      expect(repository.assignments.single.status, DayToDayTaskStatus.skipped);
      expect(repository.assignments.single.justification, 'Felt tired today');
    });
  });
}
