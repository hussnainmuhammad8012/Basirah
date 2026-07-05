import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../entities/day_to_day_task_assignment.dart';
import '../repositories/day_to_day_tasks_repository.dart';

class UpdateDayToDayTaskAssignmentUseCase {
  const UpdateDayToDayTaskAssignmentUseCase(this._repository);

  final DayToDayTasksRepository _repository;

  Future<Result<DayToDayTaskAssignment>> call(
    DayToDayTaskAssignment assignment, {
    required DayToDayTaskStatus status,
    String? justification,
  }) async {
    try {
      final DateTime now = DateTime.now().toUtc();
      final DayToDayTaskAssignment updated = assignment.copyWith(
        status: status,
        justification: justification?.trim().isEmpty ?? true ? null : justification,
        updatedAt: now,
      );

      await _repository.updateAssignment(updated);
      return Success<DayToDayTaskAssignment>(updated);
    } catch (e) {
      return Failure<DayToDayTaskAssignment>(DatabaseFailure('Failed to update task assignment: $e'));
    }
  }
}
