/// Unit tests for [BackupRecordMapper] (plan section 18, "Unit tests").
library;

import 'package:basirah/core/database/app_database.dart';
import 'package:basirah/features/backup_restore/data/mappers/backup_record_mapper.dart';
import 'package:basirah/features/backup_restore/domain/entities/backup_record.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromRow maps every field, including a null errorMessage', () {
    final DateTime createdAt = DateTime.utc(2024, 5, 1, 9, 30);
    final BackupHistoryRow row = BackupHistoryRow(
      id: 'backup-1',
      backupType: 'manualLocal',
      destination: 'local',
      fileName: 'basirah-backup-2024-05-01-09-30.basirahbackup',
      createdAt: createdAt,
      status: 'success',
    );

    final BackupRecord record = BackupRecordMapper.fromRow(row);

    expect(record.id, 'backup-1');
    expect(record.backupType, BackupType.manualLocal);
    expect(record.destination, BackupDestination.local);
    expect(record.fileName, row.fileName);
    expect(record.createdAt, createdAt);
    expect(record.status, BackupStatus.success);
    expect(record.errorMessage, isNull);
  });

  test('fromRow falls back to safe defaults for unrecognized stored enum values', () {
    final BackupHistoryRow row = BackupHistoryRow(
      id: 'backup-2',
      backupType: 'some-future-type',
      destination: 'some-future-destination',
      fileName: 'x.basirahbackup',
      createdAt: DateTime.utc(2024),
      status: 'some-future-status',
    );

    final BackupRecord record = BackupRecordMapper.fromRow(row);

    expect(record.backupType, BackupType.manualLocal);
    expect(record.destination, BackupDestination.local);
    expect(record.status, BackupStatus.success);
  });

  test('toCompanion round-trips a failed backup with an error message', () {
    final BackupRecord withDate = BackupRecord(
      id: 'backup-3',
      backupType: BackupType.scheduledLocal,
      destination: BackupDestination.local,
      fileName: 'basirah-backup-2024-06-01-00-00.basirahbackup',
      createdAt: DateTime.utc(2024, 6, 1),
      status: BackupStatus.failed,
      errorMessage: 'Incorrect passphrase.',
    );

    final BackupHistoryCompanion companion = BackupRecordMapper.toCompanion(withDate);

    expect(companion.id.value, 'backup-3');
    expect(companion.backupType.value, 'scheduledLocal');
    expect(companion.destination.value, 'local');
    expect(companion.status.value, 'failed');
    expect(companion.errorMessage.value, 'Incorrect passphrase.');

    final BackupRecord roundTripped = BackupRecordMapper.fromRow(
      BackupHistoryRow(
        id: companion.id.value,
        backupType: companion.backupType.value,
        destination: companion.destination.value,
        fileName: companion.fileName.value,
        createdAt: companion.createdAt.value,
        status: companion.status.value,
        errorMessage: companion.errorMessage.value,
      ),
    );
    expect(roundTripped, withDate);
  });
}
