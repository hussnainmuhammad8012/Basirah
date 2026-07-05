import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../entities/day_to_day_task.dart';
import '../repositories/day_to_day_tasks_repository.dart';

class ToggleDayToDayTaskActiveUseCase {
  const ToggleDayToDayTaskActiveUseCase(this._repository);

  final DayToDayTasksRepository _repository;

  Future<Result<DayToDayTask>> call(DayToDayTask task) async {
    try {
      final DateTime now = DateTime.now().toUtc();
      final DayToDayTask updated = task.copyWith(
        isActive: !task.isActive,
        updatedAt: now,
      );

      await _repository.updateTask(updated);
      return Success<DayToDayTask>(updated);
    } catch (e) {
      return Failure<DayToDayTask>(DatabaseFailure('Failed to toggle task active state: $e'));
    }
  }
}
