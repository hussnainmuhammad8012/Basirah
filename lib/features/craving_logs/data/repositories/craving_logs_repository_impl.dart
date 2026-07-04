/// Drift-backed implementation of [CravingLogsRepository].
library;

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/urge_logs_dao.dart';
import '../../domain/entities/craving_catalog_item.dart';
import '../../domain/entities/craving_cycle.dart';
import '../../domain/entities/craving_event.dart';
import '../../domain/repositories/craving_logs_repository.dart';
import '../mappers/craving_catalog_item_mapper.dart';
import '../mappers/craving_cycle_mapper.dart';
import '../mappers/craving_event_mapper.dart';

class CravingLogsRepositoryImpl implements CravingLogsRepository {
  const CravingLogsRepositoryImpl(this._dao);

  final UrgeLogsDao _dao;

  @override
  Stream<List<CravingCatalogItem>> watchActiveCravingCatalog() {
    return _dao.watchActiveCravingCatalog().map(
        (List<CravingCatalogRow> rows) => rows.map(CravingCatalogItemMapper.fromRow).toList(growable: false));
  }

  @override
  Future<CravingCatalogItem?> getCravingCatalogById(String id) async {
    final CravingCatalogRow? row = await _dao.getCravingCatalogById(id);
    return row == null ? null : CravingCatalogItemMapper.fromRow(row);
  }

  @override
  Stream<CravingCatalogItem?> watchCravingCatalogById(String id) {
    return _dao
        .watchCravingCatalogById(id)
        .map((CravingCatalogRow? row) => row == null ? null : CravingCatalogItemMapper.fromRow(row));
  }

  @override
  Future<void> addCravingCatalogItem(CravingCatalogItem item) {
    return _dao.insertCravingCatalog(CravingCatalogItemMapper.toCompanion(item));
  }

  @override
  Future<void> updateCravingCatalogItem(CravingCatalogItem item) {
    return _dao.updateCravingCatalog(CravingCatalogItemMapper.toCompanion(item));
  }

  @override
  Future<void> softDeleteCravingCatalogItem(String id) {
    return _dao.softDeleteCravingCatalog(id, DateTime.now().toUtc());
  }

  @override
  Stream<List<CravingCycle>> watchAllCravingCycles({int limit = 100}) {
    return _dao
        .watchAllCravingCycles(limit: limit)
        .map((List<CravingCycleRow> rows) => rows.map(CravingCycleMapper.fromRow).toList(growable: false));
  }

  @override
  Stream<CravingCycle?> watchCravingCycleById(String id) {
    return _dao
        .watchCravingCycleById(id)
        .map((CravingCycleRow? row) => row == null ? null : CravingCycleMapper.fromRow(row));
  }

  @override
  Future<CravingCycle?> getCravingCycleById(String id) async {
    final CravingCycleRow? row = await _dao.getCravingCycleById(id);
    return row == null ? null : CravingCycleMapper.fromRow(row);
  }

  @override
  Future<CravingCycle?> findActiveCycleForCatalog(String catalogId) async {
    final CravingCycleRow? row = await _dao.findActiveCycleForCatalog(catalogId);
    return row == null ? null : CravingCycleMapper.fromRow(row);
  }

  @override
  Future<void> createCravingCycle(CravingCycle cycle) {
    return _dao.insertCravingCycle(CravingCycleMapper.toCompanion(cycle));
  }

  @override
  Future<void> updateCravingCycle(CravingCycle cycle) {
    return _dao.updateCravingCycle(CravingCycleMapper.toCompanion(cycle));
  }

  @override
  Stream<List<CravingEvent>> watchEventsForCycle(String cycleId) {
    return _dao
        .watchEventsForCycle(cycleId)
        .map((List<CravingEventRow> rows) => rows.map(CravingEventMapper.fromRow).toList(growable: false));
  }

  @override
  Future<List<CravingEvent>> getEventsForCycle(String cycleId) async {
    final List<CravingEventRow> rows = await _dao.getEventsForCycle(cycleId);
    return rows.map(CravingEventMapper.fromRow).toList(growable: false);
  }

  @override
  Future<CravingEvent?> getLastEventForCycle(String cycleId) async {
    final CravingEventRow? row = await _dao.getLastEventForCycle(cycleId);
    return row == null ? null : CravingEventMapper.fromRow(row);
  }

  @override
  Stream<List<CravingEvent>> watchRecentCravingEvents({int limit = 50}) {
    return _dao
        .watchRecentCravingEvents(limit: limit)
        .map((List<CravingEventRow> rows) => rows.map(CravingEventMapper.fromRow).toList(growable: false));
  }

  @override
  Future<void> addCravingEvent(CravingEvent event) {
    return _dao.insertCravingEvent(CravingEventMapper.toCompanion(event));
  }
}
