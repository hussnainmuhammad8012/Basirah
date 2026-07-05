import '../entities/day_to_day_task.dart';
import '../entities/day_to_day_task_assignment.dart';

abstract class DayToDayTasksRepository {
  Stream<List<DayToDayTask>> watchAllTasks();
  Stream<List<DayToDayTask>> watchActiveTasks();
  Future<List<DayToDayTask>> getActiveTasks();
  Stream<DayToDayTask?> watchTaskById(String id);
  Future<DayToDayTask?> getTaskById(String id);
  Future<void> createTask(DayToDayTask task);
  Future<void> updateTask(DayToDayTask task);
  Future<void> softDeleteTask(String id, DateTime deletedAt);

  Stream<List<DayToDayTaskAssignment>> watchAssignmentsForDay(String dayPlanId);
  Future<List<DayToDayTaskAssignment>> getAssignmentsForDay(String dayPlanId);
  Future<void> createAssignment(DayToDayTaskAssignment assignment);
  Future<void> updateAssignment(DayToDayTaskAssignment assignment);
}
