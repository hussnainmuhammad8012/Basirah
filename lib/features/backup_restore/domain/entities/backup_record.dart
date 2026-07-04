/// Domain entity for a row of backup history (plan section 7.13 and 8.3,
/// `backup_history` table).
///
/// Stable string values live in `BackupTypeValues`/`BackupDestinationValues`/
/// `BackupStatusValues` (`core/database/tables/backup_tables.dart`); these
/// enums are the domain-layer mirror, mapped in `backup_record_mapper.dart`.
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'backup_record.freezed.dart';

enum BackupType { manualLocal, scheduledLocal, googleDrive }

enum BackupDestination { local, googleDrive }

enum BackupStatus { success, failed, inProgress }

@freezed
abstract class BackupRecord with _$BackupRecord {
  const factory BackupRecord({
    required String id,
    required BackupType backupType,
    required BackupDestination destination,
    required String fileName,
    required DateTime createdAt,
    @Default(BackupStatus.success) BackupStatus status,
    String? errorMessage,
  }) = _BackupRecord;
}
