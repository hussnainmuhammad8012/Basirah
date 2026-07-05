/// Database tests (plan section 18, "Database tests").
///
/// Covers fresh latest-schema database creation and basic goal/requirement
/// relationship behavior, including soft delete. Uses an in-memory
/// (unencrypted) database since these are not real personal data fixtures.
library;

import 'package:basirah/core/database/app_database.dart';
import 'package:basirah/core/database/database_connection.dart';
import 'package:basirah/core/database/tables/goals_table.dart';
import 'package:basirah/core/database/tables/day_to_day_tasks_table.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(openTestConnection());
  });

  tearDown(() async {
    await database.close();
  });

  test('creates a fresh database at the latest schema version', () async {
    expect(database.schemaVersion, 2);
    final List<GoalRow> goals = await database.goalsDao.getGoalById('missing').then(
          (row) => row == null ? <GoalRow>[] : <GoalRow>[row],
        );
    expect(goals, isEmpty);
  });

  test('inserts and reads back a goal', () async {
    final DateTime now = DateTime.now().toUtc();
    await database.goalsDao.insertGoal(
      GoalsCompanion.insert(
        id: 'goal-1',
        title: 'Finish the app',
        createdAt: now,
        updatedAt: now,
      ),
    );

    final GoalRow? goal = await database.goalsDao.getGoalById('goal-1');
    expect(goal, isNotNull);
    expect(goal!.title, 'Finish the app');
    expect(goal.status, GoalStatusValues.draft);
  });

  test('soft-deleting a goal keeps the row but hides it from active list', () async {
    final DateTime now = DateTime.now().toUtc();
    await database.goalsDao.insertGoal(
      GoalsCompanion.insert(id: 'goal-2', title: 'Temp goal', createdAt: now, updatedAt: now),
    );

    await database.goalsDao.softDeleteGoal('goal-2', now.add(const Duration(minutes: 1)));

    final GoalRow? stillThere = await database.goalsDao.getGoalById('goal-2');
    expect(stillThere, isNotNull);
    expect(stillThere!.deletedAt, isNotNull);

    final List<GoalRow> activeGoals = await database.goalsDao.watchAllGoals().first;
    expect(activeGoals.any((g) => g.id == 'goal-2'), isFalse);
  });

  test('nested requirements link to a goal and to a parent requirement', () async {
    final DateTime now = DateTime.now().toUtc();
    await database.goalsDao.insertGoal(
      GoalsCompanion.insert(id: 'goal-3', title: 'Learn Flutter', createdAt: now, updatedAt: now),
    );

    await database.requirementsDao.insertRequirement(
      RequirementsCompanion.insert(
        id: 'req-parent',
        title: 'Build core app',
        goalId: const Value<String?>('goal-3'),
        createdAt: now,
        updatedAt: now,
      ),
    );
    await database.requirementsDao.insertRequirement(
      RequirementsCompanion.insert(
        id: 'req-child',
        title: 'Implement database',
        goalId: const Value<String?>('goal-3'),
        parentRequirementId: const Value<String?>('req-parent'),
        createdAt: now,
        updatedAt: now,
      ),
    );

    final List<RequirementRow> forGoal =
        await database.requirementsDao.watchRequirementsForGoal('goal-3').first;
    expect(forGoal.length, 2);

    final List<RequirementRow> children =
        await database.requirementsDao.watchChildRequirements('req-parent').first;
    expect(children, hasLength(1));
    expect(children.single.id, 'req-child');
  });

  test('deleting a goal sets requirement goalId to null instead of deleting it', () async {
    final DateTime now = DateTime.now().toUtc();
    await database.goalsDao.insertGoal(
      GoalsCompanion.insert(id: 'goal-4', title: 'Disposable goal', createdAt: now, updatedAt: now),
    );
    await database.requirementsDao.insertRequirement(
      RequirementsCompanion.insert(
        id: 'req-orphan',
        title: 'Orphaned requirement',
        goalId: const Value<String?>('goal-4'),
        createdAt: now,
        updatedAt: now,
      ),
    );

    await database.goalsDao.hardDeleteGoal('goal-4');

    final RequirementRow? requirement =
        await database.requirementsDao.getRequirementById('req-orphan');
    expect(requirement, isNotNull);
    expect(requirement!.goalId, isNull);
  });

  test('day-to-day tasks templates and assignments database CRUD', () async {
    final DateTime now = DateTime.now().toUtc();

    // Create template
    await database.dayToDayTasksDao.insertTask(
      DayToDayTasksCompanion.insert(
        id: 'task-1',
        title: 'Exercise daily',
        createdAt: now,
        updatedAt: now,
      ),
    );

    final List<DayToDayTaskRow> tasks = await database.dayToDayTasksDao.watchAllTasks().first;
    expect(tasks, hasLength(1));
    expect(tasks.single.title, 'Exercise daily');

    // Create day plan
    await database.daysDao.insertDayPlan(
      DayPlansCompanion.insert(
        id: 'day-1',
        localDate: now,
        plannedStartAt: Value<DateTime>(now),
        createdAt: now,
        updatedAt: now,
      ),
    );

    // Create assignment
    await database.dayToDayTasksDao.insertAssignment(
      DayToDayTaskAssignmentsCompanion.insert(
        id: 'assign-1',
        dayPlanId: 'day-1',
        taskId: const Value<String?>('task-1'),
        title: 'Exercise daily',
        createdAt: now,
        updatedAt: now,
      ),
    );

    final List<DayToDayTaskAssignmentRow> assigns =
        await database.dayToDayTasksDao.getAssignmentsForDay('day-1');
    expect(assigns, hasLength(1));
    expect(assigns.single.title, 'Exercise daily');
    expect(assigns.single.status, DayToDayTaskStatusValues.pending);

    // Update assignment status
    await database.dayToDayTasksDao.updateAssignment(
      DayToDayTaskAssignmentsCompanion(
        id: const Value<String>('assign-1'),
        dayPlanId: const Value<String>('day-1'),
        title: const Value<String>('Exercise daily'),
        status: const Value<String>(DayToDayTaskStatusValues.followed),
        justificationDeltaJson: const Value<String?>('Done on time'),
        createdAt: Value<DateTime>(now),
        updatedAt: Value<DateTime>(now),
      ),
    );

    final List<DayToDayTaskAssignmentRow> updatedAssigns =
        await database.dayToDayTasksDao.getAssignmentsForDay('day-1');
    expect(updatedAssigns.single.status, DayToDayTaskStatusValues.followed);
    expect(updatedAssigns.single.justificationDeltaJson, 'Done on time');

    // Soft delete template
    await database.dayToDayTasksDao.softDeleteTask('task-1', now);
    final List<DayToDayTaskRow> activeTasks = await database.dayToDayTasksDao.watchActiveTasks().first;
    expect(activeTasks, isEmpty);

    final DayToDayTaskRow? softDeleted = await database.dayToDayTasksDao.getTaskById('task-1');
    expect(softDeleted, isNotNull);
    expect(softDeleted!.deletedAt, isNotNull);
  });
}
