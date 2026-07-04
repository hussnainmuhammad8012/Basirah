/// Drift-backed implementation of [ProcrastinationLogsRepository].
library;

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/urge_logs_dao.dart';
import '../../domain/entities/procrastination_catalog_item.dart';
import '../../domain/entities/procrastination_cycle.dart';
import '../../domain/entities/procrastination_event.dart';
import '../../domain/repositories/procrastination_logs_repository.dart';
import '../mappers/procrastination_catalog_item_mapper.dart';
import '../mappers/procrastination_cycle_mapper.dart';
import '../mappers/procrastination_event_mapper.dart';

class ProcrastinationLogsRepositoryImpl implements ProcrastinationLogsRepository {
  const ProcrastinationLogsRepositoryImpl(this._dao);

  final UrgeLogsDao _dao;

  @override
  Stream<List<ProcrastinationCatalogItem>> watchActiveProcrastinationCatalog() {
    return _dao.watchActiveProcrastinationCatalog().map((List<ProcrastinationCatalogRow> rows) =>
        rows.map(ProcrastinationCatalogItemMapper.fromRow).toList(growable: false));
  }

  @override
  Future<ProcrastinationCatalogItem?> getProcrastinationCatalogById(String id) async {
    final ProcrastinationCatalogRow? row = await _dao.getProcrastinationCatalogById(id);
    return row == null ? null : ProcrastinationCatalogItemMapper.fromRow(row);
  }

  @override
  Stream<ProcrastinationCatalogItem?> watchProcrastinationCatalogById(String id) {
    return _dao.watchProcrastinationCatalogById(id).map((ProcrastinationCatalogRow? row) =>
        row == null ? null : ProcrastinationCatalogItemMapper.fromRow(row));
  }

  @override
  Future<void> addProcrastinationCatalogItem(ProcrastinationCatalogItem item) {
    return _dao.insertProcrastinationCatalog(ProcrastinationCatalogItemMapper.toCompanion(item));
  }

  @override
  Future<void> updateProcrastinationCatalogItem(ProcrastinationCatalogItem item) {
    return _dao.updateProcrastinationCatalog(ProcrastinationCatalogItemMapper.toCompanion(item));
  }

  @override
  Future<void> softDeleteProcrastinationCatalogItem(String id) {
    return _dao.softDeleteProcrastinationCatalog(id, DateTime.now().toUtc());
  }

  @override
  Stream<List<ProcrastinationCycle>> watchAllProcrastinationCycles({int limit = 100}) {
    return _dao.watchAllProcrastinationCycles(limit: limit).map(
        (List<ProcrastinationCycleRow> rows) =>
            rows.map(ProcrastinationCycleMapper.fromRow).toList(growable: false));
  }

  @override
  Stream<ProcrastinationCycle?> watchProcrastinationCycleById(String id) {
    return _dao.watchProcrastinationCycleById(id).map((ProcrastinationCycleRow? row) =>
        row == null ? null : ProcrastinationCycleMapper.fromRow(row));
  }

  @override
  Future<ProcrastinationCycle?> getProcrastinationCycleById(String id) async {
    final ProcrastinationCycleRow? row = await _dao.getProcrastinationCycleById(id);
    return row == null ? null : ProcrastinationCycleMapper.fromRow(row);
  }

  @override
  Future<ProcrastinationCycle?> findActiveCycleForOwner({String? goalId, String? requirementId}) async {
    final ProcrastinationCycleRow? row =
        await _dao.findActiveCycleForOwner(goalId: goalId, requirementId: requirementId);
    return row == null ? null : ProcrastinationCycleMapper.fromRow(row);
  }

  @override
  Future<void> createProcrastinationCycle(ProcrastinationCycle cycle) {
    return _dao.insertProcrastinationCycle(ProcrastinationCycleMapper.toCompanion(cycle));
  }

  @override
  Future<void> updateProcrastinationCycle(ProcrastinationCycle cycle) {
    return _dao.updateProcrastinationCycle(ProcrastinationCycleMapper.toCompanion(cycle));
  }

  @override
  Stream<List<ProcrastinationEvent>> watchEventsForCycle(String cycleId) {
    return _dao.watchEventsForProcrastinationCycle(cycleId).map((List<ProcrastinationEventRow> rows) =>
        rows.map(ProcrastinationEventMapper.fromRow).toList(growable: false));
  }

  @override
  Future<List<ProcrastinationEvent>> getEventsForCycle(String cycleId) async {
    final List<ProcrastinationEventRow> rows = await _dao.getEventsForProcrastinationCycle(cycleId);
    return rows.map(ProcrastinationEventMapper.fromRow).toList(growable: false);
  }

  @override
  Future<ProcrastinationEvent?> getLastEventForCycle(String cycleId) async {
    final ProcrastinationEventRow? row = await _dao.getLastEventForProcrastinationCycle(cycleId);
    return row == null ? null : ProcrastinationEventMapper.fromRow(row);
  }

  @override
  Stream<List<ProcrastinationEvent>> watchRecentProcrastinationEvents({int limit = 50}) {
    return _dao.watchRecentProcrastinationEvents(limit: limit).map(
        (List<ProcrastinationEventRow> rows) =>
            rows.map(ProcrastinationEventMapper.fromRow).toList(growable: false));
  }

  @override
  Future<void> addProcrastinationEvent(ProcrastinationEvent event) {
    return _dao.insertProcrastinationEvent(ProcrastinationEventMapper.toCompanion(event));
  }
}
