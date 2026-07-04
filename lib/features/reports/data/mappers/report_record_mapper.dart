/// Maps between the `reports` Drift row and the `ReportRecord` domain
/// entity. Unrecognized stored enum values fall back to a safe default
/// rather than throwing (plan section 8.2, backward compatibility).
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/backup_tables.dart';
import '../../domain/entities/report_record.dart';

abstract final class ReportRecordMapper {
  static ReportRecord fromRow(ReportRow row) {
    return ReportRecord(
      id: row.id,
      reportType: _parseReportType(row.reportType),
      format: _parseFormat(row.format),
      title: row.title,
      dateRangeStart: row.dateRangeStart,
      dateRangeEnd: row.dateRangeEnd,
      goalId: row.goalId,
      requirementId: row.requirementId,
      filePath: row.filePath,
      createdAt: row.createdAt,
    );
  }

  static ReportsCompanion toCompanion(ReportRecord record) {
    return ReportsCompanion(
      id: Value<String>(record.id),
      reportType: Value<String>(_reportTypeToString(record.reportType)),
      format: Value<String>(_formatToString(record.format)),
      title: Value<String>(record.title),
      dateRangeStart: Value<DateTime?>(record.dateRangeStart),
      dateRangeEnd: Value<DateTime?>(record.dateRangeEnd),
      goalId: Value<String?>(record.goalId),
      requirementId: Value<String?>(record.requirementId),
      filePath: Value<String?>(record.filePath),
      createdAt: Value<DateTime>(record.createdAt),
    );
  }

  static ReportType _parseReportType(String value) {
    switch (value) {
      case ReportTypeValues.daily:
        return ReportType.daily;
      case ReportTypeValues.weekly:
        return ReportType.weekly;
      case ReportTypeValues.monthly:
        return ReportType.monthly;
      case ReportTypeValues.yearly:
        return ReportType.yearly;
      case ReportTypeValues.customRange:
        return ReportType.customRange;
      case ReportTypeValues.goal:
        return ReportType.goal;
      case ReportTypeValues.requirement:
        return ReportType.requirement;
      case ReportTypeValues.cravingPattern:
        return ReportType.cravingPattern;
      case ReportTypeValues.procrastinationPattern:
        return ReportType.procrastinationPattern;
      case ReportTypeValues.cycleRepetition:
        return ReportType.cycleRepetition;
      case ReportTypeValues.cycleGroup:
        return ReportType.cycleGroup;
      default:
        return ReportType.daily;
    }
  }

  static String _reportTypeToString(ReportType type) {
    switch (type) {
      case ReportType.daily:
        return ReportTypeValues.daily;
      case ReportType.weekly:
        return ReportTypeValues.weekly;
      case ReportType.monthly:
        return ReportTypeValues.monthly;
      case ReportType.yearly:
        return ReportTypeValues.yearly;
      case ReportType.customRange:
        return ReportTypeValues.customRange;
      case ReportType.goal:
        return ReportTypeValues.goal;
      case ReportType.requirement:
        return ReportTypeValues.requirement;
      case ReportType.cravingPattern:
        return ReportTypeValues.cravingPattern;
      case ReportType.procrastinationPattern:
        return ReportTypeValues.procrastinationPattern;
      case ReportType.cycleRepetition:
        return ReportTypeValues.cycleRepetition;
      case ReportType.cycleGroup:
        return ReportTypeValues.cycleGroup;
    }
  }

  static ReportFormat _parseFormat(String value) {
    switch (value) {
      case ReportFormatValues.markdown:
        return ReportFormat.markdown;
      case ReportFormatValues.pdf:
        return ReportFormat.pdf;
      default:
        return ReportFormat.markdown;
    }
  }

  static String _formatToString(ReportFormat format) {
    switch (format) {
      case ReportFormat.markdown:
        return ReportFormatValues.markdown;
      case ReportFormat.pdf:
        return ReportFormatValues.pdf;
    }
  }
}
