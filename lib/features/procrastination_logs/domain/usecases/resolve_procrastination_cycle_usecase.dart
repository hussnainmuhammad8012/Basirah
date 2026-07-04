/// Use case: close out a procrastination cycle once the avoidance loop is
/// broken (plan section 7.9, "Procrastination cycle fields": status,
/// final outcome, what finally broke the cycle, reflection).
library;

import '../../../../core/domain/urge_enums.dart';
import '../entities/procrastination_cycle.dart';
import '../repositories/procrastination_logs_repository.dart';

class ResolveProcrastinationCycleUseCase {
  const ResolveProcrastinationCycleUseCase(this._repository);

  final ProcrastinationLogsRepository _repository;

  Future<void> call(
    ProcrastinationCycle cycle, {
    required CycleStatus status,
    ProcrastinationOutcome? finalOutcome,
    String? whatBrokeCycle,
    String? reflection,
  }) async {
    final DateTime now = DateTime.now().toUtc();
    await _repository.updateProcrastinationCycle(
      cycle.copyWith(
        status: status,
        endedAt: now,
        finalOutcome: finalOutcome ?? cycle.finalOutcome,
        whatBrokeCycle: whatBrokeCycle ?? cycle.whatBrokeCycle,
        reflection: reflection ?? cycle.reflection,
        updatedAt: now,
      ),
    );
  }
}
