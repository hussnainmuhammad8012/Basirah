/// Repository contract for backup history (plan section 7.13).
library;

import '../entities/backup_record.dart';

abstract interface class BackupRepository {
  Stream<List<BackupRecord>> watchRecentBackups({int limit = 20});

  Future<BackupRecord?> getMostRecentSuccessfulBackup();

  Future<void> recordBackup(BackupRecord record);

  Future<void> deleteBackupRecord(String id);
}
