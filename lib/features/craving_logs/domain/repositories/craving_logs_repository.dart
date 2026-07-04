/// Repository contract for craving catalog items, cycles, and events
/// (plan section 7.8).
library;

import '../entities/craving_catalog_item.dart';
import '../entities/craving_cycle.dart';
import '../entities/craving_event.dart';

abstract class CravingLogsRepository {
  Stream<List<CravingCatalogItem>> watchActiveCravingCatalog();

  Future<CravingCatalogItem?> getCravingCatalogById(String id);

  Stream<CravingCatalogItem?> watchCravingCatalogById(String id);

  Future<void> addCravingCatalogItem(CravingCatalogItem item);

  Future<void> updateCravingCatalogItem(CravingCatalogItem item);

  Future<void> softDeleteCravingCatalogItem(String id);

  Stream<List<CravingCycle>> watchAllCravingCycles({int limit});

  Stream<CravingCycle?> watchCravingCycleById(String id);

  Future<CravingCycle?> getCravingCycleById(String id);

  Future<CravingCycle?> findActiveCycleForCatalog(String catalogId);

  Future<void> createCravingCycle(CravingCycle cycle);

  Future<void> updateCravingCycle(CravingCycle cycle);

  Stream<List<CravingEvent>> watchEventsForCycle(String cycleId);

  Future<List<CravingEvent>> getEventsForCycle(String cycleId);

  Future<CravingEvent?> getLastEventForCycle(String cycleId);

  Stream<List<CravingEvent>> watchRecentCravingEvents({int limit});

  Future<void> addCravingEvent(CravingEvent event);
}
