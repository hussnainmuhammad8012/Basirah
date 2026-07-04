/// Drift-backed implementation of [BackupRepository].
library;

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/backup_history_dao.dart';
import '../../domain/entities/backup_record.dart';
import '../../domain/repositories/backup_repository.dart';
import '../mappers/backup_record_mapper.dart';

class BackupRepositoryImpl implements BackupRepository {
  const BackupRepositoryImpl(this._dao);

  final BackupHistoryDao _dao;

  @override
  Stream<List<BackupRecord>> watchRecentBackups({int limit = 20}) {
    return _dao
        .watchRecentBackups(limit: limit)
        .map((List<BackupHistoryRow> rows) => rows.map(BackupRecordMapper.fromRow).toList(growable: false));
  }

  @override
  Future<BackupRecord?> getMostRecentSuccessfulBackup() async {
    final BackupHistoryRow? row = await _dao.getMostRecentSuccessfulBackup();
    return row == null ? null : BackupRecordMapper.fromRow(row);
  }

  @override
  Future<void> recordBackup(BackupRecord record) {
    return _dao.insertBackupRecord(BackupRecordMapper.toCompanion(record));
  }

  @override
  Future<void> deleteBackupRecord(String id) {
    return _dao.deleteBackupRecord(id);
  }
}
