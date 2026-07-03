/// Use case: create a new requirement, optionally nested under a parent.
library;

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/id_generator.dart';
import '../entities/requirement.dart';
import '../repositories/requirements_repository.dart';

class CreateRequirementUseCase {
  const CreateRequirementUseCase(this._repository);

  final RequirementsRepository _repository;

  Future<Result<Requirement>> call({
    required String goalId,
    String? parentRequirementId,
    required String title,
    String? description,
    String? whyFits,
    int? importanceRating,
    DateTime? expectedStartAt,
    DateTime? expectedEndAt,
    int sortOrder = 0,
  }) async {
    if (title.trim().isEmpty) {
      return const Failure<Requirement>(
        ValidationFailure('Requirement title cannot be empty.'),
      );
    }
    if (importanceRating != null && (importanceRating < 1 || importanceRating > 10)) {
      return const Failure<Requirement>(
        ValidationFailure('Importance rating must be between 1 and 10.'),
      );
    }

    final DateTime now = DateTime.now().toUtc();
    final Requirement requirement = Requirement(
      id: IdGenerator.newId(),
      goalId: goalId,
      parentRequirementId: parentRequirementId,
      title: title.trim(),
      description: description,
      whyFits: whyFits,
      importanceRating: importanceRating,
      expectedStartAt: expectedStartAt,
      expectedEndAt: expectedEndAt,
      status: RequirementStatus.notStarted,
      sortOrder: sortOrder,
      createdAt: now,
      updatedAt: now,
    );

    try {
      await _repository.createRequirement(requirement);
      return Success<Requirement>(requirement);
    } catch (e) {
      return Failure<Requirement>(DatabaseFailure('Failed to create requirement: $e'));
    }
  }
}
