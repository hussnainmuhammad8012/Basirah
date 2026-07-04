/// Riverpod providers wiring the procrastination logs feature together.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/procrastination_logs_repository_impl.dart';
import '../../domain/entities/procrastination_catalog_item.dart';
import '../../domain/entities/procrastination_cycle.dart';
import '../../domain/entities/procrastination_event.dart';
import '../../domain/repositories/procrastination_logs_repository.dart';
import '../../domain/usecases/assign_procrastination_cycle_group_usecase.dart';
import '../../domain/usecases/log_procrastination_event_usecase.dart';
import '../../domain/usecases/manage_procrastination_catalog_usecase.dart';
import '../../domain/usecases/resolve_procrastination_cycle_usecase.dart';

final Provider<ProcrastinationLogsRepository> procrastinationLogsRepositoryProvider =
    Provider<ProcrastinationLogsRepository>(
  (Ref ref) => ProcrastinationLogsRepositoryImpl(ref.watch(urgeLogsDaoProvider)),
);

final Provider<ManageProcrastinationCatalogUseCase> manageProcrastinationCatalogUseCaseProvider =
    Provider<ManageProcrastinationCatalogUseCase>(
  (Ref ref) => ManageProcrastinationCatalogUseCase(ref.watch(procrastinationLogsRepositoryProvider)),
);

final Provider<LogProcrastinationEventUseCase> logProcrastinationEventUseCaseProvider =
    Provider<LogProcrastinationEventUseCase>(
  (Ref ref) => LogProcrastinationEventUseCase(ref.watch(procrastinationLogsRepositoryProvider)),
);

final Provider<ResolveProcrastinationCycleUseCase> resolveProcrastinationCycleUseCaseProvider =
    Provider<ResolveProcrastinationCycleUseCase>(
  (Ref ref) => ResolveProcrastinationCycleUseCase(ref.watch(procrastinationLogsRepositoryProvider)),
);

final Provider<AssignProcrastinationCycleGroupUseCase> assignProcrastinationCycleGroupUseCaseProvider =
    Provider<AssignProcrastinationCycleGroupUseCase>(
  (Ref ref) =>
      AssignProcrastinationCycleGroupUseCase(ref.watch(procrastinationLogsRepositoryProvider)),
);

final StreamProvider<List<ProcrastinationCatalogItem>> activeProcrastinationCatalogProvider =
    StreamProvider<List<ProcrastinationCatalogItem>>(
  (Ref ref) => ref.watch(procrastinationLogsRepositoryProvider).watchActiveProcrastinationCatalog(),
);

final StreamProviderFamily<ProcrastinationCatalogItem?, String> procrastinationCatalogByIdProvider =
    StreamProvider.family<ProcrastinationCatalogItem?, String>(
  (Ref ref, String id) =>
      ref.watch(procrastinationLogsRepositoryProvider).watchProcrastinationCatalogById(id),
);

final StreamProvider<List<ProcrastinationCycle>> allProcrastinationCyclesProvider =
    StreamProvider<List<ProcrastinationCycle>>(
  (Ref ref) => ref.watch(procrastinationLogsRepositoryProvider).watchAllProcrastinationCycles(),
);

final StreamProviderFamily<ProcrastinationCycle?, String> procrastinationCycleByIdProvider =
    StreamProvider.family<ProcrastinationCycle?, String>(
  (Ref ref, String id) =>
      ref.watch(procrastinationLogsRepositoryProvider).watchProcrastinationCycleById(id),
);

final StreamProviderFamily<List<ProcrastinationEvent>, String> eventsForProcrastinationCycleProvider =
    StreamProvider.family<List<ProcrastinationEvent>, String>(
  (Ref ref, String cycleId) =>
      ref.watch(procrastinationLogsRepositoryProvider).watchEventsForCycle(cycleId),
);

final StreamProvider<List<ProcrastinationEvent>> recentProcrastinationEventsProvider =
    StreamProvider<List<ProcrastinationEvent>>(
  (Ref ref) => ref.watch(procrastinationLogsRepositoryProvider).watchRecentProcrastinationEvents(),
);
