/// Use case: update an existing requirement.
library;

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../entities/requirement.dart';
import '../repositories/requirements_repository.dart';

class UpdateRequirementUseCase {
  const UpdateRequirementUseCase(this._repository);

  final RequirementsRepository _repository;

  Future<Result<Requirement>> call(Requirement requirement) async {
    if (requirement.title.trim().isEmpty) {
      return const Failure<Requirement>(
        ValidationFailure('Requirement title cannot be empty.'),
      );
    }

    Requirement updated = requirement.copyWith(updatedAt: DateTime.now().toUtc());

    if (updated.status == RequirementStatus.completed && updated.completedAt == null) {
      updated = updated.copyWith(completedAt: DateTime.now().toUtc());
    }

    try {
      await _repository.updateRequirement(updated);
      return Success<Requirement>(updated);
    } catch (e) {
      return Failure<Requirement>(DatabaseFailure('Failed to update requirement: $e'));
    }
  }
}
