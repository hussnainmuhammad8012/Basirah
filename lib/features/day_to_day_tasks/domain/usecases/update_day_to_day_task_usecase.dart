import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../entities/day_to_day_task.dart';
import '../repositories/day_to_day_tasks_repository.dart';

class UpdateDayToDayTaskUseCase {
  const UpdateDayToDayTaskUseCase(this._repository);

  final DayToDayTasksRepository _repository;

  Future<Result<DayToDayTask>> call(
    DayToDayTask task, {
    required String title,
    String? description,
    String? why,
    bool? isActive,
  }) async {
    if (title.trim().isEmpty) {
      return const Failure<DayToDayTask>(ValidationFailure('Title cannot be empty.'));
    }

    try {
      final DateTime now = DateTime.now().toUtc();
      final DayToDayTask updated = task.copyWith(
        title: title.trim(),
        description: description?.trim().isEmpty ?? true ? null : description,
        why: why?.trim().isEmpty ?? true ? null : why,
        isActive: isActive ?? task.isActive,
        updatedAt: now,
      );

      await _repository.updateTask(updated);
      return Success<DayToDayTask>(updated);
    } catch (e) {
      return Failure<DayToDayTask>(DatabaseFailure('Failed to update day-to-day task: $e'));
    }
  }
}
