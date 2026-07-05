import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/id_generator.dart';
import '../entities/day_to_day_task.dart';
import '../repositories/day_to_day_tasks_repository.dart';

class CreateDayToDayTaskUseCase {
  const CreateDayToDayTaskUseCase(this._repository);

  final DayToDayTasksRepository _repository;

  Future<Result<DayToDayTask>> call({
    required String title,
    String? description,
    String? why,
  }) async {
    if (title.trim().isEmpty) {
      return const Failure<DayToDayTask>(ValidationFailure('Title cannot be empty.'));
    }

    try {
      final DateTime now = DateTime.now().toUtc();
      final DayToDayTask task = DayToDayTask(
        id: IdGenerator.newId(),
        title: title.trim(),
        description: description?.trim().isEmpty ?? true ? null : description,
        why: why?.trim().isEmpty ?? true ? null : why,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );

      await _repository.createTask(task);
      return Success<DayToDayTask>(task);
    } catch (e) {
      return Failure<DayToDayTask>(DatabaseFailure('Failed to create day-to-day task: $e'));
    }
  }
}
