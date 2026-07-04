/// Use case: assign or clear the optional cycle group on a procrastination
/// cycle (plan section 7.10, "Group behavior": "A procrastination cycle
/// can belong to one optional group ... User can change or remove a group
/// later").
library;

import '../entities/procrastination_cycle.dart';
import '../repositories/procrastination_logs_repository.dart';

class AssignProcrastinationCycleGroupUseCase {
  const AssignProcrastinationCycleGroupUseCase(this._repository);

  final ProcrastinationLogsRepository _repository;

  Future<void> call(ProcrastinationCycle cycle, String? cycleGroupId) {
    return _repository.updateProcrastinationCycle(
      cycle.copyWith(cycleGroupId: cycleGroupId, updatedAt: DateTime.now().toUtc()),
    );
  }
}
