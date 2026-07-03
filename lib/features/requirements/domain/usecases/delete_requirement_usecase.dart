/// Use case: soft-delete a requirement.
library;

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../repositories/requirements_repository.dart';

class DeleteRequirementUseCase {
  const DeleteRequirementUseCase(this._repository);

  final RequirementsRepository _repository;

  Future<Result<void>> call(String requirementId) async {
    try {
      await _repository.deleteRequirement(requirementId);
      return const Success<void>(null);
    } catch (e) {
      return Failure<void>(DatabaseFailure('Failed to delete requirement: $e'));
    }
  }
}
