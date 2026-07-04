/// Riverpod providers wiring the requirements feature together.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/daos/metrics_dao.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/requirements_repository_impl.dart';
import '../../domain/entities/requirement.dart';
import '../../domain/repositories/requirements_repository.dart';
import '../../domain/usecases/calculate_requirement_resistance_usecase.dart';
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

final StreamProvider<List<Requirement>> allRequirementsProvider = StreamProvider<List<Requirement>>(
  (Ref ref) => ref.watch(requirementsRepositoryProvider).watchAllRequirements(),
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

final Provider<CalculateRequirementResistanceUseCase> calculateRequirementResistanceUseCaseProvider =
    Provider<CalculateRequirementResistanceUseCase>(
  (Ref ref) => const CalculateRequirementResistanceUseCase(),
);

/// Computes a requirement's resistance snapshot from `MetricsDao`
/// aggregates (plan section 7.5, "Resistance score"). A plain
/// `FutureProvider.family` rather than a stream: resistance is derived
/// from several one-off aggregate queries and is recomputed whenever the
/// screen reloads, rather than needing live updates mid-view.
final FutureProviderFamily<RequirementResistanceSnapshot, String> requirementResistanceProvider =
    FutureProvider.family<RequirementResistanceSnapshot, String>((Ref ref, String requirementId) async {
  final MetricsDao metricsDao = ref.watch(metricsDaoProvider);
  final ProcrastinationStats procrastinationStats =
      await metricsDao.getRequirementProcrastinationStats(requirementId);
  final CravingOutcomeCounts cravingCounts = await metricsDao.getRequirementCravingOutcomeCounts(requirementId);
  final WorkStats workStats = await metricsDao.getRequirementWorkStats(requirementId);
  final int plannedNotCompletedDays = await metricsDao.countPlannedNotCompletedDayTargets(requirementId);

  return ref.watch(calculateRequirementResistanceUseCaseProvider).call(
        procrastinationMinutes: procrastinationStats.totalMinutes,
        procrastinationEventCount: procrastinationStats.eventCount,
        failedOrGreyCravingCount: cravingCounts.failed + cravingCounts.grey,
        averageQualityRating: workStats.averageQuality,
        plannedNotCompletedDays: plannedNotCompletedDays,
      );
});
