import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/day_to_day_tasks_dao.dart';
import '../../domain/entities/day_to_day_task.dart';
import '../../domain/entities/day_to_day_task_assignment.dart';
import '../../domain/repositories/day_to_day_tasks_repository.dart';
import '../mappers/day_to_day_task_assignment_mapper.dart';
import '../mappers/day_to_day_task_mapper.dart';

class DayToDayTasksRepositoryImpl implements DayToDayTasksRepository {
  const DayToDayTasksRepositoryImpl(this._dao);

  final DayToDayTasksDao _dao;

  @override
  Stream<List<DayToDayTask>> watchAllTasks() {
    return _dao.watchAllTasks().map((List<DayToDayTaskRow> rows) =>
        rows.map(DayToDayTaskMapper.fromRow).toList(growable: false));
  }

  @override
  Stream<List<DayToDayTask>> watchActiveTasks() {
    return _dao.watchActiveTasks().map((List<DayToDayTaskRow> rows) =>
        rows.map(DayToDayTaskMapper.fromRow).toList(growable: false));
  }

  @override
  Future<List<DayToDayTask>> getActiveTasks() async {
    final List<DayToDayTaskRow> rows = await _dao.getActiveTasks();
    return rows.map(DayToDayTaskMapper.fromRow).toList(growable: false);
  }

  @override
  Stream<DayToDayTask?> watchTaskById(String id) {
    return _dao.watchTaskById(id).map((DayToDayTaskRow? row) =>
        row == null ? null : DayToDayTaskMapper.fromRow(row));
  }

  @override
  Future<DayToDayTask?> getTaskById(String id) async {
    final DayToDayTaskRow? row = await _dao.getTaskById(id);
    return row == null ? null : DayToDayTaskMapper.fromRow(row);
  }

  @override
  Future<void> createTask(DayToDayTask task) {
    return _dao.insertTask(DayToDayTaskMapper.toCompanion(task));
  }

  @override
  Future<void> updateTask(DayToDayTask task) {
    return _dao.updateTask(DayToDayTaskMapper.toCompanion(task));
  }

  @override
  Future<void> softDeleteTask(String id, DateTime deletedAt) {
    return _dao.softDeleteTask(id, deletedAt);
  }

  @override
  Stream<List<DayToDayTaskAssignment>> watchAssignmentsForDay(String dayPlanId) {
    return _dao.watchAssignmentsForDay(dayPlanId).map(
        (List<DayToDayTaskAssignmentRow> rows) =>
            rows.map(DayToDayTaskAssignmentMapper.fromRow).toList(growable: false));
  }

  @override
  Future<List<DayToDayTaskAssignment>> getAssignmentsForDay(String dayPlanId) async {
    final List<DayToDayTaskAssignmentRow> rows = await _dao.getAssignmentsForDay(dayPlanId);
    return rows.map(DayToDayTaskAssignmentMapper.fromRow).toList(growable: false);
  }

  @override
  Future<void> createAssignment(DayToDayTaskAssignment assignment) {
    return _dao.insertAssignment(DayToDayTaskAssignmentMapper.toCompanion(assignment));
  }

  @override
  Future<void> updateAssignment(DayToDayTaskAssignment assignment) {
    return _dao.updateAssignment(DayToDayTaskAssignmentMapper.toCompanion(assignment));
  }
}
