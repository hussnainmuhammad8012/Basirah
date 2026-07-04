/// Repository contract for requirements.
library;

import '../entities/requirement.dart';

abstract class RequirementsRepository {
  Stream<List<Requirement>> watchRequirementsForGoal(String goalId);

  /// Every non-deleted requirement across all goals (plan section 7.11,
  /// "Dashboard sections": "Requirement resistance").
  Stream<List<Requirement>> watchAllRequirements();

  Stream<List<Requirement>> watchChildRequirements(String parentRequirementId);

  Stream<Requirement?> watchRequirementById(String id);

  Future<Requirement?> getRequirementById(String id);

  Future<void> createRequirement(Requirement requirement);

  Future<void> updateRequirement(Requirement requirement);

  /// Soft-deletes the requirement; historical logs linked to it are
  /// preserved (plan section 8.2).
  Future<void> deleteRequirement(String id);
}
