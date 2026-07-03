/// Riverpod providers wiring the requirements feature together.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/requirements_repository_impl.dart';
import '../../domain/entities/requirement.dart';
import '../../domain/repositories/requirements_repository.dart';
import '../../domain/usecases/create_requirement_usecase.dart';
import '../../domain/usecases/delete_requirement_usecase.dart';
import '../../domain/usecases/update_requirement_usecase.dart';

final Provider<RequirementsRepository> requirementsRepositoryProvider =
    Provider<RequirementsRepository>(
  (Ref ref) => RequirementsRepositoryImpl(ref.watch(requirementsDaoProvider)),
);

final Provider<CreateRequirementUseCase> createRequirementUseCaseProvider =
    Provider<CreateRequirementUseCase>(
  (Ref ref) => CreateRequirementUseCase(ref.watch(requirementsRepositoryProvider)),
);

final Provider<UpdateRequirementUseCase> updateRequirementUseCaseProvider =
    Provider<UpdateRequirementUseCase>(
  (Ref ref) => UpdateRequirementUseCase(ref.watch(requirementsRepositoryProvider)),
);

final Provider<DeleteRequirementUseCase> deleteRequirementUseCaseProvider =
    Provider<DeleteRequirementUseCase>(
  (Ref ref) => DeleteRequirementUseCase(ref.watch(requirementsRepositoryProvider)),
);

final StreamProviderFamily<List<Requirement>, String> requirementsForGoalProvider =
    StreamProvider.family<List<Requirement>, String>(
  (Ref ref, String goalId) =>
      ref.watch(requirementsRepositoryProvider).watchRequirementsForGoal(goalId),
);

final StreamProviderFamily<List<Requirement>, String> childRequirementsProvider =
    StreamProvider.family<List<Requirement>, String>(
  (Ref ref, String parentRequirementId) =>
      ref.watch(requirementsRepositoryProvider).watchChildRequirements(parentRequirementId),
);

final StreamProviderFamily<Requirement?, String> requirementByIdProvider =
    StreamProvider.family<Requirement?, String>(
  (Ref ref, String requirementId) =>
      ref.watch(requirementsRepositoryProvider).watchRequirementById(requirementId),
);
