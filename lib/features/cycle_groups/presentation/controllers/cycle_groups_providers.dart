/// Riverpod providers wiring the cycle groups feature together.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/cycle_groups_repository_impl.dart';
import '../../domain/entities/cycle_group.dart';
import '../../domain/repositories/cycle_groups_repository.dart';
import '../../domain/usecases/manage_cycle_groups_usecase.dart';

final Provider<CycleGroupsRepository> cycleGroupsRepositoryProvider = Provider<CycleGroupsRepository>(
  (Ref ref) => CycleGroupsRepositoryImpl(ref.watch(urgeLogsDaoProvider)),
);

final Provider<ManageCycleGroupsUseCase> manageCycleGroupsUseCaseProvider =
    Provider<ManageCycleGroupsUseCase>(
  (Ref ref) => ManageCycleGroupsUseCase(ref.watch(cycleGroupsRepositoryProvider)),
);

final StreamProvider<List<CycleGroup>> activeCycleGroupsProvider = StreamProvider<List<CycleGroup>>(
  (Ref ref) => ref.watch(cycleGroupsRepositoryProvider).watchActiveCycleGroups(),
);
