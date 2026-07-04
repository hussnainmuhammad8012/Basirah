/// Drift-backed implementation of [RequirementsRepository].
library;

import '../../../../core/database/daos/requirements_dao.dart';
import '../../domain/entities/requirement.dart';
import '../../domain/repositories/requirements_repository.dart';
import '../mappers/requirement_mapper.dart';

class RequirementsRepositoryImpl implements RequirementsRepository {
  const RequirementsRepositoryImpl(this._dao);

  final RequirementsDao _dao;

  @override
  Stream<List<Requirement>> watchRequirementsForGoal(String goalId) {
    return _dao.watchRequirementsForGoal(goalId).map(
          (rows) => rows.map(RequirementMapper.fromRow).toList(growable: false),
        );
  }

  @override
  Stream<List<Requirement>> watchAllRequirements() {
    return _dao.watchAllRequirements().map(
          (rows) => rows.map(RequirementMapper.fromRow).toList(growable: false),
        );
  }

  @override
  Stream<List<Requirement>> watchChildRequirements(String parentRequirementId) {
    return _dao.watchChildRequirements(parentRequirementId).map(
          (rows) => rows.map(RequirementMapper.fromRow).toList(growable: false),
        );
  }

  @override
  Stream<Requirement?> watchRequirementById(String id) {
    return _dao
        .watchRequirementById(id)
        .map((row) => row == null ? null : RequirementMapper.fromRow(row));
  }

  @override
  Future<Requirement?> getRequirementById(String id) async {
    final row = await _dao.getRequirementById(id);
    return row == null ? null : RequirementMapper.fromRow(row);
  }

  @override
  Future<void> createRequirement(Requirement requirement) {
    return _dao.insertRequirement(RequirementMapper.toCompanion(requirement));
  }

  @override
  Future<void> updateRequirement(Requirement requirement) {
    return _dao.updateRequirement(RequirementMapper.toCompanion(requirement));
  }

  @override
  Future<void> deleteRequirement(String id) {
    return _dao.softDeleteRequirement(id, DateTime.now().toUtc());
  }
}
