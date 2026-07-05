/// Data access object for the `day_to_day_tasks` and `day_to_day_task_assignments` tables.
library;

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/day_to_day_tasks_table.dart';

part 'day_to_day_tasks_dao.g.dart';

@DriftAccessor(tables: <Type>[DayToDayTasks, DayToDayTaskAssignments])
class DayToDayTasksDao extends DatabaseAccessor<AppDatabase> with _$DayToDayTasksDaoMixin {
  DayToDayTasksDao(super.db);

  // ---- Day to day task templates (catalog) ----

  Stream<List<DayToDayTaskRow>> watchAllTasks() {
    return (select(dayToDayTasks)
          ..where((DayToDayTasks t) => t.deletedAt.isNull())
          ..orderBy(<OrderClauseGenerator<DayToDayTasks>>[
            (DayToDayTasks t) => OrderingTerm.desc(t.isActive),
            (DayToDayTasks t) => OrderingTerm.desc(t.createdAt),
          ]))
        .watch();
  }

  Stream<List<DayToDayTaskRow>> watchActiveTasks() {
    return (select(dayToDayTasks)
          ..where((DayToDayTasks t) => t.deletedAt.isNull() & t.isActive.equals(true))
          ..orderBy(<OrderClauseGenerator<DayToDayTasks>>[
            (DayToDayTasks t) => OrderingTerm.desc(t.createdAt),
          ]))
        .watch();
  }

  Future<List<DayToDayTaskRow>> getActiveTasks() {
    return (select(dayToDayTasks)
          ..where((DayToDayTasks t) => t.deletedAt.isNull() & t.isActive.equals(true))
          ..orderBy(<OrderClauseGenerator<DayToDayTasks>>[
            (DayToDayTasks t) => OrderingTerm.desc(t.createdAt),
          ]))
        .get();
  }

  Stream<DayToDayTaskRow?> watchTaskById(String id) {
    return (select(dayToDayTasks)..where((DayToDayTasks t) => t.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<DayToDayTaskRow?> getTaskById(String id) {
    return (select(dayToDayTasks)..where((DayToDayTasks t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertTask(DayToDayTasksCompanion entry) => into(dayToDayTasks).insert(entry);

  Future<bool> updateTask(DayToDayTasksCompanion entry) => update(dayToDayTasks).replace(entry);

  Future<void> softDeleteTask(String id, DateTime deletedAt) {
    return (update(dayToDayTasks)..where((DayToDayTasks t) => t.id.equals(id))).write(
      DayToDayTasksCompanion(
        deletedAt: Value<DateTime?>(deletedAt),
        updatedAt: Value<DateTime>(deletedAt),
      ),
    );
  }

  // ---- Daily assignments ----

  Stream<List<DayToDayTaskAssignmentRow>> watchAssignmentsForDay(String dayPlanId) {
    return (select(dayToDayTaskAssignments)
          ..where((DayToDayTaskAssignments a) => a.dayPlanId.equals(dayPlanId))
          ..orderBy(<OrderClauseGenerator<DayToDayTaskAssignments>>[
            (DayToDayTaskAssignments a) => OrderingTerm.asc(a.createdAt),
          ]))
        .watch();
  }

  Future<List<DayToDayTaskAssignmentRow>> getAssignmentsForDay(String dayPlanId) {
    return (select(dayToDayTaskAssignments)
          ..where((DayToDayTaskAssignments a) => a.dayPlanId.equals(dayPlanId))
          ..orderBy(<OrderClauseGenerator<DayToDayTaskAssignments>>[
            (DayToDayTaskAssignments a) => OrderingTerm.asc(a.createdAt),
          ]))
        .get();
  }

  Future<void> insertAssignment(DayToDayTaskAssignmentsCompanion entry) =>
      into(dayToDayTaskAssignments).insert(entry);

  Future<bool> updateAssignment(DayToDayTaskAssignmentsCompanion entry) =>
      update(dayToDayTaskAssignments).replace(entry);
}
