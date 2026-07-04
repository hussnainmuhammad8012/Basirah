/// Repository contract for procrastination catalog items, cycles, and
/// events (plan section 7.9).
library;

import '../entities/procrastination_catalog_item.dart';
import '../entities/procrastination_cycle.dart';
import '../entities/procrastination_event.dart';

abstract class ProcrastinationLogsRepository {
  Stream<List<ProcrastinationCatalogItem>> watchActiveProcrastinationCatalog();

  Future<ProcrastinationCatalogItem?> getProcrastinationCatalogById(String id);

  Stream<ProcrastinationCatalogItem?> watchProcrastinationCatalogById(String id);

  Future<void> addProcrastinationCatalogItem(ProcrastinationCatalogItem item);

  Future<void> updateProcrastinationCatalogItem(ProcrastinationCatalogItem item);

  Future<void> softDeleteProcrastinationCatalogItem(String id);

  Stream<List<ProcrastinationCycle>> watchAllProcrastinationCycles({int limit});

  Stream<ProcrastinationCycle?> watchProcrastinationCycleById(String id);

  Future<ProcrastinationCycle?> getProcrastinationCycleById(String id);

  Future<ProcrastinationCycle?> findActiveCycleForOwner({String? goalId, String? requirementId});

  Future<void> createProcrastinationCycle(ProcrastinationCycle cycle);

  Future<void> updateProcrastinationCycle(ProcrastinationCycle cycle);

  Stream<List<ProcrastinationEvent>> watchEventsForCycle(String cycleId);

  Future<List<ProcrastinationEvent>> getEventsForCycle(String cycleId);

  Future<ProcrastinationEvent?> getLastEventForCycle(String cycleId);

  Stream<List<ProcrastinationEvent>> watchRecentProcrastinationEvents({int limit});

  Future<void> addProcrastinationEvent(ProcrastinationEvent event);
}
