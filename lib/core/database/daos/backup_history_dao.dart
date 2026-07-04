/// Data access object for the `backup_history` table (plan sections 7.13
/// and 8.3). Tracks every manual/scheduled/Google Drive backup attempt so
/// the Backup & Restore screen can show "last backup" date and a short
/// history list.
library;

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/backup_tables.dart';

part 'backup_history_dao.g.dart';

@DriftAccessor(tables: <Type>[BackupHistory])
class BackupHistoryDao extends DatabaseAccessor<AppDatabase>
    with _$BackupHistoryDaoMixin {
  BackupHistoryDao(super.db);

  Stream<List<BackupHistoryRow>> watchRecentBackups({int limit = 20}) {
    return (select(backupHistory)
          ..orderBy(<OrderClauseGenerator<BackupHistory>>[
            (BackupHistory b) => OrderingTerm.desc(b.createdAt),
          ])
          ..limit(limit))
        .watch();
  }

  Future<BackupHistoryRow?> getMostRecentSuccessfulBackup() {
    return (select(backupHistory)
          ..where((BackupHistory b) => b.status.equals(BackupStatusValues.success))
          ..orderBy(<OrderClauseGenerator<BackupHistory>>[
            (BackupHistory b) => OrderingTerm.desc(b.createdAt),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> insertBackupRecord(BackupHistoryCompanion entry) {
    return into(backupHistory).insert(entry);
  }

  Future<void> deleteBackupRecord(String id) {
    return (delete(backupHistory)..where((BackupHistory b) => b.id.equals(id))).go();
  }
}
