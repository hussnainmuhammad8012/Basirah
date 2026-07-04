/// Repository contract for optional cycle groups (plan section 7.10).
library;

import '../entities/cycle_group.dart';

abstract class CycleGroupsRepository {
  Stream<List<CycleGroup>> watchActiveCycleGroups();

  Future<CycleGroup?> getCycleGroupById(String id);

  Future<void> addCycleGroup(CycleGroup group);

  Future<void> updateCycleGroup(CycleGroup group);

  Future<void> softDeleteCycleGroup(String id);
}
