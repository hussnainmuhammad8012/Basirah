/// Use case: close out a craving cycle once the repeated urge wave has
/// passed (plan section 7.8, "Craving cycle fields": status, final
/// outcome, reflection, what finally stopped or weakened the cycle).
library;

import '../../../../core/domain/urge_enums.dart';
import '../entities/craving_cycle.dart';
import '../repositories/craving_logs_repository.dart';

class ResolveCravingCycleUseCase {
  const ResolveCravingCycleUseCase(this._repository);

  final CravingLogsRepository _repository;

  Future<void> call(
    CravingCycle cycle, {
    required CycleStatus status,
    UrgeOutcome? finalOutcome,
    String? reflection,
    String? whatStoppedIt,
  }) async {
    final DateTime now = DateTime.now().toUtc();
    await _repository.updateCravingCycle(
      cycle.copyWith(
        status: status,
        endedAt: now,
        finalOutcome: finalOutcome ?? cycle.finalOutcome,
        reflection: reflection ?? cycle.reflection,
        whatStoppedIt: whatStoppedIt ?? cycle.whatStoppedIt,
        updatedAt: now,
      ),
    );
  }
}
