/// Drift-backed implementation of [CycleGroupsRepository].
library;

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/urge_logs_dao.dart';
import '../../domain/entities/cycle_group.dart';
import '../../domain/repositories/cycle_groups_repository.dart';
import '../mappers/cycle_group_mapper.dart';

class CycleGroupsRepositoryImpl implements CycleGroupsRepository {
  const CycleGroupsRepositoryImpl(this._dao);

  final UrgeLogsDao _dao;

  @override
  Stream<List<CycleGroup>> watchActiveCycleGroups() {
    return _dao
        .watchActiveCycleGroups()
        .map((List<CycleGroupRow> rows) => rows.map(CycleGroupMapper.fromRow).toList(growable: false));
  }

  @override
  Future<CycleGroup?> getCycleGroupById(String id) async {
    final CycleGroupRow? row = await _dao.getCycleGroupById(id);
    return row == null ? null : CycleGroupMapper.fromRow(row);
  }

  @override
  Future<void> addCycleGroup(CycleGroup group) {
    return _dao.insertCycleGroup(CycleGroupMapper.toCompanion(group));
  }

  @override
  Future<void> updateCycleGroup(CycleGroup group) {
    return _dao.updateCycleGroup(CycleGroupMapper.toCompanion(group));
  }

  @override
  Future<void> softDeleteCycleGroup(String id) {
    return _dao.softDeleteCycleGroup(id, DateTime.now().toUtc());
  }
}
