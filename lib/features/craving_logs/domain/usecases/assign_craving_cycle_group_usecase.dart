/// Use case: assign or clear the optional cycle group on a craving cycle
/// (plan section 7.10, "Group behavior": "A craving cycle can belong to
/// one optional group ... User can change or remove a group later").
library;

import '../entities/craving_cycle.dart';
import '../repositories/craving_logs_repository.dart';

class AssignCravingCycleGroupUseCase {
  const AssignCravingCycleGroupUseCase(this._repository);

  final CravingLogsRepository _repository;

  Future<void> call(CravingCycle cycle, String? cycleGroupId) {
    return _repository.updateCravingCycle(
      cycle.copyWith(cycleGroupId: cycleGroupId, updatedAt: DateTime.now().toUtc()),
    );
  }
}
