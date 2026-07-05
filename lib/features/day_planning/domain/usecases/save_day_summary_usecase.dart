import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/utils/id_generator.dart';
import '../entities/day_plan.dart';
import '../repositories/day_planning_repository.dart';

class SaveDaySummaryUseCase {
  const SaveDaySummaryUseCase(this._repository);

  final DayPlanningRepository _repository;

  /// Saves the daily [summary] (a Quill Delta JSON string) for [localDate].
  ///
  /// If a day plan already exists for this date, updates its summary field.
  /// If no plan exists, creates a new completed plan specifically to hold this summary.
  Future<Result<DayPlan>> call({
    required DateTime localDate,
    required String summary,
  }) async {
    final DateTime normalizedDate = DateTimeUtils.localDateOnly(localDate);
    final DateTime now = DateTime.now().toUtc();

    try {
      final DayPlan? existing = await _repository.getDayPlanForDate(normalizedDate);
      if (existing != null) {
        final DayPlan updated = existing.copyWith(
          summary: summary,
          status: existing.status == DayStatus.planned || existing.status == DayStatus.active
              ? DayStatus.completed
              : existing.status,
          endOfDayAt: existing.endOfDayAt ?? now,
          updatedAt: now,
        );
        await _repository.updateDayPlan(updated);
        return Success<DayPlan>(updated);
      } else {
        final DayPlan newPlan = DayPlan(
          id: IdGenerator.newId(),
          localDate: normalizedDate,
          dayType: DayType.singleGoal,
          status: DayStatus.completed,
          endOfDayAt: now,
          summary: summary,
          createdAt: now,
          updatedAt: now,
        );
        await _repository.createDayPlan(newPlan, targets: const [], commitments: const []);
        return Success<DayPlan>(newPlan);
      }
    } catch (e) {
      return Failure<DayPlan>(DatabaseFailure('Failed to save daily summary: $e'));
    }
  }
}
