/// Riverpod providers wiring the Backup & Restore feature together (plan
/// section 7.13).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/backup_repository_impl.dart';
import '../../data/services/backup_service.dart';
import '../../domain/entities/backup_record.dart';
import '../../domain/repositories/backup_repository.dart';

final Provider<BackupRepository> backupRepositoryProvider = Provider<BackupRepository>(
  (Ref ref) => BackupRepositoryImpl(ref.watch(backupHistoryDaoProvider)),
);

/// Not a singleton `Provider` on purpose: [BackupService.restoreFromPackage]
/// closes the injected [AppDatabase], so a fresh instance must be built
/// for each backup/restore attempt after an app restart re-creates the
/// database. `ref.watch` on `appDatabaseProvider` ensures that happens.
final Provider<BackupService> backupServiceProvider = Provider<BackupService>((Ref ref) {
  return BackupService(
    database: ref.watch(appDatabaseProvider),
    encryptionKeyService: ref.watch(encryptionKeyServiceProvider),
  );
});

final StreamProvider<List<BackupRecord>> recentBackupsProvider =
    StreamProvider<List<BackupRecord>>((Ref ref) {
  return ref.watch(backupRepositoryProvider).watchRecentBackups();
});
