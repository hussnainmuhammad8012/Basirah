/// Use case: finalize the end-of-day review (plan section 7.6,
/// "End-of-day flow", step 6: final daily reflection).
///
/// Commitments and targets are updated individually via
/// [UpdateDayCommitmentUseCase] / [UpdateDayTargetUseCase] before this is
/// called; this use case only finalizes the day plan itself.
library;

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../entities/day_plan.dart';
import '../repositories/day_planning_repository.dart';

class CompleteEndOfDayUseCase {
  const CompleteEndOfDayUseCase(this._repository);

  final DayPlanningRepository _repository;

  /// [reflection] should combine "what worked", "what failed", and "the
  /// main lesson" (the day_plans table has a single reflection column;
  /// see docs/local/module_docs/day_planning.md for the exact formatting
  /// convention). [tomorrowRisk] answers "what should be avoided
  /// tomorrow" and is surfaced again on the next day's start flow.
  Future<Result<DayPlan>> call(
    DayPlan dayPlan, {
    String? reflection,
    String? tomorrowRisk,
    String? summary,
  }) async {
    final DateTime now = DateTime.now().toUtc();
    final DayPlan updated = dayPlan.copyWith(
      status: DayStatus.completed,
      endOfDayAt: now,
      reflection: reflection ?? dayPlan.reflection,
      tomorrowRisk: tomorrowRisk ?? dayPlan.tomorrowRisk,
      summary: summary ?? dayPlan.summary,
      updatedAt: now,
    );

    try {
      await _repository.updateDayPlan(updated);
      return Success<DayPlan>(updated);
    } catch (e) {
      return Failure<DayPlan>(DatabaseFailure('Failed to complete end-of-day review: $e'));
    }
  }
}
