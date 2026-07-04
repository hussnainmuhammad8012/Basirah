/// Drift-backed implementation of [ReportsRepository].
library;

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/reports_dao.dart';
import '../../domain/entities/report_record.dart';
import '../../domain/repositories/reports_repository.dart';
import '../mappers/report_record_mapper.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  const ReportsRepositoryImpl(this._dao);

  final ReportsDao _dao;

  @override
  Stream<List<ReportRecord>> watchRecentReports({int limit = 50}) {
    return _dao
        .watchRecentReports(limit: limit)
        .map((List<ReportRow> rows) => rows.map(ReportRecordMapper.fromRow).toList(growable: false));
  }

  @override
  Future<void> recordReportExport(ReportRecord record) {
    return _dao.insertReportRecord(ReportRecordMapper.toCompanion(record));
  }

  @override
  Future<void> deleteReportRecord(String id) {
    return _dao.deleteReportRecord(id);
  }
}
