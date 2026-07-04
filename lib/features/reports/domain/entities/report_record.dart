/// Domain entity for a row of report export history (plan section 7.12
/// and 8.3, `reports` table).
///
/// Stable string values live in `ReportTypeValues`/`ReportFormatValues`
/// (`core/database/tables/backup_tables.dart`); these enums are the
/// domain-layer mirror, mapped in `report_record_mapper.dart`.
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'report_record.freezed.dart';

enum ReportType {
  daily,
  weekly,
  monthly,
  yearly,
  customRange,
  goal,
  requirement,
  cravingPattern,
  procrastinationPattern,
  cycleRepetition,
  cycleGroup,
}

enum ReportFormat { markdown, pdf }

@freezed
abstract class ReportRecord with _$ReportRecord {
  const factory ReportRecord({
    required String id,
    required ReportType reportType,
    @Default(ReportFormat.markdown) ReportFormat format,
    required String title,
    DateTime? dateRangeStart,
    DateTime? dateRangeEnd,
    String? goalId,
    String? requirementId,
    String? filePath,
    required DateTime createdAt,
  }) = _ReportRecord;
}
