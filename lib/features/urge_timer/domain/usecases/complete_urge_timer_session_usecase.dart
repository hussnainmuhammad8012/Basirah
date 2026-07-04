/// Use case: persist the outcome of a 90-second timer session, whether it
/// ran to completion, was interrupted, or the user chose "finish later"
/// (plan section 7.7, "Timer flow" steps 7-8 and "Important UX decision").
library;

import '../../../../core/domain/urge_enums.dart';
import '../entities/urge_timer_session.dart';
import '../repositories/urge_timer_repository.dart';

class CompleteUrgeTimerSessionUseCase {
  const CompleteUrgeTimerSessionUseCase(this._repository);

  final UrgeTimerRepository _repository;

  Future<UrgeTimerSession> call(
    UrgeTimerSession session, {
    required bool wasCompleted,
    required bool wasInterrupted,
    required int completedDurationSeconds,
    UrgeOutcome? outcome,
    TimerSelectedType? selectedType,
    String? cravingCycleId,
    String? cravingEventId,
    String? procrastinationCycleId,
    String? procrastinationEventId,
  }) async {
    final DateTime now = DateTime.now().toUtc();
    final UrgeTimerSession updated = session.copyWith(
      endedAt: now,
      completedDurationSeconds: completedDurationSeconds,
      wasCompleted: wasCompleted,
      wasInterrupted: wasInterrupted,
      outcome: outcome ?? session.outcome,
      selectedType: selectedType ?? session.selectedType,
      cravingCycleId: cravingCycleId ?? session.cravingCycleId,
      cravingEventId: cravingEventId ?? session.cravingEventId,
      procrastinationCycleId: procrastinationCycleId ?? session.procrastinationCycleId,
      procrastinationEventId: procrastinationEventId ?? session.procrastinationEventId,
      updatedAt: now,
    );
    await _repository.updateTimerSession(updated);
    return updated;
  }
}
