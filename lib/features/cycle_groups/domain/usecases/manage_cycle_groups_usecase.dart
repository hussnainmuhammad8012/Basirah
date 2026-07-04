/// Use case: create, edit, and retire cycle groups (plan section 7.10).
library;

import '../../../../core/domain/urge_enums.dart';
import '../../../../core/utils/id_generator.dart';
import '../entities/cycle_group.dart';
import '../repositories/cycle_groups_repository.dart';

class ManageCycleGroupsUseCase {
  const ManageCycleGroupsUseCase(this._repository);

  final CycleGroupsRepository _repository;

  Future<void> add({
    required String name,
    String? description,
    CycleGroupType groupType = CycleGroupType.mixed,
    int? colorValue,
    String? iconName,
  }) async {
    final DateTime now = DateTime.now().toUtc();
    await _repository.addCycleGroup(
      CycleGroup(
        id: IdGenerator.newId(),
        name: name.trim(),
        description: description,
        groupType: groupType,
        colorValue: colorValue,
        iconName: iconName,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> update(
    CycleGroup group, {
    required String name,
    String? description,
    CycleGroupType? groupType,
  }) async {
    await _repository.updateCycleGroup(
      group.copyWith(
        name: name.trim(),
        description: description,
        groupType: groupType ?? group.groupType,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> retire(String id) => _repository.softDeleteCycleGroup(id);
}
