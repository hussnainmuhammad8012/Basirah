/// Maps between the `backup_history` Drift row and the [BackupRecord]
/// domain entity. Unrecognized stored enum values fall back to a safe
/// default rather than throwing (plan section 8.2, backward
/// compatibility).
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/backup_tables.dart';
import '../../domain/entities/backup_record.dart';

abstract final class BackupRecordMapper {
  static BackupRecord fromRow(BackupHistoryRow row) {
    return BackupRecord(
      id: row.id,
      backupType: _parseType(row.backupType),
      destination: _parseDestination(row.destination),
      fileName: row.fileName,
      createdAt: row.createdAt,
      status: _parseStatus(row.status),
      errorMessage: row.errorMessage,
    );
  }

  static BackupHistoryCompanion toCompanion(BackupRecord record) {
    return BackupHistoryCompanion(
      id: Value<String>(record.id),
      backupType: Value<String>(_typeToString(record.backupType)),
      destination: Value<String>(_destinationToString(record.destination)),
      fileName: Value<String>(record.fileName),
      createdAt: Value<DateTime>(record.createdAt),
      status: Value<String>(_statusToString(record.status)),
      errorMessage: Value<String?>(record.errorMessage),
    );
  }

  static BackupType _parseType(String value) {
    switch (value) {
      case BackupTypeValues.manualLocal:
        return BackupType.manualLocal;
      case BackupTypeValues.scheduledLocal:
        return BackupType.scheduledLocal;
      case BackupTypeValues.googleDrive:
        return BackupType.googleDrive;
      default:
        return BackupType.manualLocal;
    }
  }

  static String _typeToString(BackupType type) {
    switch (type) {
      case BackupType.manualLocal:
        return BackupTypeValues.manualLocal;
      case BackupType.scheduledLocal:
        return BackupTypeValues.scheduledLocal;
      case BackupType.googleDrive:
        return BackupTypeValues.googleDrive;
    }
  }

  static BackupDestination _parseDestination(String value) {
    switch (value) {
      case BackupDestinationValues.local:
        return BackupDestination.local;
      case BackupDestinationValues.googleDrive:
        return BackupDestination.googleDrive;
      default:
        return BackupDestination.local;
    }
  }

  static String _destinationToString(BackupDestination destination) {
    switch (destination) {
      case BackupDestination.local:
        return BackupDestinationValues.local;
      case BackupDestination.googleDrive:
        return BackupDestinationValues.googleDrive;
    }
  }

  static BackupStatus _parseStatus(String value) {
    switch (value) {
      case BackupStatusValues.success:
        return BackupStatus.success;
      case BackupStatusValues.failed:
        return BackupStatus.failed;
      case BackupStatusValues.inProgress:
        return BackupStatus.inProgress;
      default:
        return BackupStatus.success;
    }
  }

  static String _statusToString(BackupStatus status) {
    switch (status) {
      case BackupStatus.success:
        return BackupStatusValues.success;
      case BackupStatus.failed:
        return BackupStatusValues.failed;
      case BackupStatus.inProgress:
        return BackupStatusValues.inProgress;
    }
  }
}
