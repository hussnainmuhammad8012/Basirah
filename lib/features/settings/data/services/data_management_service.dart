/// Backs the Settings "Data" section (plan section 7.14): database
/// integrity check and full local data deletion.
///
/// Kept separate from [BackupService] even though both touch the raw
/// database file: this service always destroys or inspects data in
/// place, while [BackupService] always goes through an encrypted
/// package. Mixing the two would make either one harder to reason about.
library;

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';

class DataManagementService {
  const DataManagementService();

  /// Runs SQLite's `PRAGMA integrity_check` against the live database.
  /// Returns `true` only if it reports a single `ok` row.
  Future<bool> checkIntegrity(AppDatabase database) async {
    final List<QueryRow> rows = await database.customSelect('PRAGMA integrity_check;').get();
    if (rows.isEmpty) {
      return false;
    }
    final Object? value = rows.first.data.values.first;
    return value?.toString() == 'ok';
  }

  /// Permanently deletes all local Basirah data by closing the database
  /// and removing its file (and WAL/SHM sidecars) from disk. The caller
  /// must restart the app afterwards (see `app/restart_widget.dart`) so a
  /// fresh, empty database is created on next open.
  Future<void> deleteAllData(AppDatabase database) async {
    await database.close();

    final Directory dir = await getApplicationDocumentsDirectory();
    final String liveDbPath = p.join(dir.path, AppConstants.databaseFileName);

    for (final String suffix in <String>['', '-wal', '-shm']) {
      final File file = File('$liveDbPath$suffix');
      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}
