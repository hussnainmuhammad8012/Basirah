/// Riverpod providers wiring the craving logs feature together.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/craving_logs_repository_impl.dart';
import '../../domain/entities/craving_catalog_item.dart';
import '../../domain/entities/craving_cycle.dart';
import '../../domain/entities/craving_event.dart';
import '../../domain/repositories/craving_logs_repository.dart';
import '../../domain/usecases/assign_craving_cycle_group_usecase.dart';
import '../../domain/usecases/log_craving_event_usecase.dart';
import '../../domain/usecases/manage_craving_catalog_usecase.dart';
import '../../domain/usecases/resolve_craving_cycle_usecase.dart';

final Provider<CravingLogsRepository> cravingLogsRepositoryProvider =
    Provider<CravingLogsRepository>(
  (Ref ref) => CravingLogsRepositoryImpl(ref.watch(urgeLogsDaoProvider)),
);

final Provider<ManageCravingCatalogUseCase> manageCravingCatalogUseCaseProvider =
    Provider<ManageCravingCatalogUseCase>(
  (Ref ref) => ManageCravingCatalogUseCase(ref.watch(cravingLogsRepositoryProvider)),
);

final Provider<LogCravingEventUseCase> logCravingEventUseCaseProvider =
    Provider<LogCravingEventUseCase>(
  (Ref ref) => LogCravingEventUseCase(ref.watch(cravingLogsRepositoryProvider)),
);

final Provider<ResolveCravingCycleUseCase> resolveCravingCycleUseCaseProvider =
    Provider<ResolveCravingCycleUseCase>(
  (Ref ref) => ResolveCravingCycleUseCase(ref.watch(cravingLogsRepositoryProvider)),
);

final Provider<AssignCravingCycleGroupUseCase> assignCravingCycleGroupUseCaseProvider =
    Provider<AssignCravingCycleGroupUseCase>(
  (Ref ref) => AssignCravingCycleGroupUseCase(ref.watch(cravingLogsRepositoryProvider)),
);

final StreamProvider<List<CravingCatalogItem>> activeCravingCatalogProvider =
    StreamProvider<List<CravingCatalogItem>>(
  (Ref ref) => ref.watch(cravingLogsRepositoryProvider).watchActiveCravingCatalog(),
);

final StreamProviderFamily<CravingCatalogItem?, String> cravingCatalogByIdProvider =
    StreamProvider.family<CravingCatalogItem?, String>(
  (Ref ref, String id) => ref.watch(cravingLogsRepositoryProvider).watchCravingCatalogById(id),
);

final StreamProvider<List<CravingCycle>> allCravingCyclesProvider =
    StreamProvider<List<CravingCycle>>(
  (Ref ref) => ref.watch(cravingLogsRepositoryProvider).watchAllCravingCycles(),
);

final StreamProviderFamily<CravingCycle?, String> cravingCycleByIdProvider =
    StreamProvider.family<CravingCycle?, String>(
  (Ref ref, String id) => ref.watch(cravingLogsRepositoryProvider).watchCravingCycleById(id),
);

final StreamProviderFamily<List<CravingEvent>, String> eventsForCravingCycleProvider =
    StreamProvider.family<List<CravingEvent>, String>(
  (Ref ref, String cycleId) =>
      ref.watch(cravingLogsRepositoryProvider).watchEventsForCycle(cycleId),
);

final StreamProvider<List<CravingEvent>> recentCravingEventsProvider =
    StreamProvider<List<CravingEvent>>(
  (Ref ref) => ref.watch(cravingLogsRepositoryProvider).watchRecentCravingEvents(),
);
