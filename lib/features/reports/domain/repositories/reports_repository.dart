/// Repository contract for report export history (plan section 7.12 and
/// 8.3, `reports` table). Building report *content* is handled by the
/// `Build*ReportUseCase`s in `domain/usecases`, which are pure and do not
/// need a repository; this repository only persists a record of what was
/// exported, when, and to where.
library;

import '../entities/report_record.dart';

abstract class ReportsRepository {
  Stream<List<ReportRecord>> watchRecentReports({int limit = 50});

  Future<void> recordReportExport(ReportRecord record);

  Future<void> deleteReportRecord(String id);
}
