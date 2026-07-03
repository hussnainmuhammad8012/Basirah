/// Defines `reports`, `backup_history`, and `app_settings` tables
/// (plan sections 7.12, 7.13, 7.14, and 8.3).
library;

import 'package:drift/drift.dart';
import 'goals_table.dart';
import 'requirements_table.dart';

class ReportTypeValues {
  static const String daily = 'daily';
  static const String weekly = 'weekly';
  static const String monthly = 'monthly';
  static const String yearly = 'yearly';
  static const String customRange = 'customRange';
  static const String goal = 'goal';
  static const String requirement = 'requirement';
  static const String cravingPattern = 'cravingPattern';
  static const String procrastinationPattern = 'procrastinationPattern';
  static const String cycleRepetition = 'cycleRepetition';
  static const String cycleGroup = 'cycleGroup';
}

class ReportFormatValues {
  static const String markdown = 'markdown';
  static const String pdf = 'pdf';
}

class BackupTypeValues {
  static const String manualLocal = 'manualLocal';
  static const String scheduledLocal = 'scheduledLocal';
  static const String googleDrive = 'googleDrive';
}

class BackupDestinationValues {
  static const String local = 'local';
  static const String googleDrive = 'googleDrive';
}

class BackupStatusValues {
  static const String success = 'success';
  static const String failed = 'failed';
  static const String inProgress = 'inProgress';
}

@DataClassName('ReportRow')
class Reports extends Table {
  TextColumn get id => text()();

  TextColumn get reportType => text()();
  TextColumn get format => text().withDefault(const Constant(ReportFormatValues.markdown))();
  TextColumn get title => text()();

  DateTimeColumn get dateRangeStart => dateTime().nullable()();
  DateTimeColumn get dateRangeEnd => dateTime().nullable()();

  TextColumn get goalId =>
      text().nullable().references(Goals, #id, onDelete: KeyAction.setNull)();
  TextColumn get requirementId =>
      text().nullable().references(Requirements, #id, onDelete: KeyAction.setNull)();

  TextColumn get filePath => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('BackupHistoryRow')
class BackupHistory extends Table {
  TextColumn get id => text()();

  TextColumn get backupType => text()();
  TextColumn get destination => text()();
  TextColumn get fileName => text()();

  DateTimeColumn get createdAt => dateTime()();

  TextColumn get status => text().withDefault(const Constant(BackupStatusValues.success))();
  TextColumn get errorMessage => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get valueJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{key};
}
