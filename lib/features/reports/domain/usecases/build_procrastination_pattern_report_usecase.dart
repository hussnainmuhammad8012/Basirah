/// Use case: build a [ReportDocument] summarizing procrastination
/// patterns over a date range (plan section 7.12, report type 9:
/// "Procrastination pattern report").
library;

import '../../../../core/database/daos/metrics_dao.dart';
import '../entities/report_document.dart';
import '../rendering/report_format_utils.dart';

class BuildProcrastinationPatternReportUseCase {
  const BuildProcrastinationPatternReportUseCase();

  ReportDocument call({
    required DateTime start,
    required DateTime endExclusive,
    required ProcrastinationStats stats,
    required List<CatalogFrequency> mostCommon,
    required List<RequirementMinutesRow> minutesByRequirement,
  }) {
    return ReportDocument(
      title: 'Procrastination Pattern Report',
      subtitle: '${ReportFormatUtils.date(start)} to ${ReportFormatUtils.date(endExclusive)}',
      generatedAt: DateTime.now(),
      sections: <ReportSection>[
        ReportSection(
          title: 'Overview',
          fields: <ReportField>[
            ReportField('Total events', '${stats.eventCount}'),
            ReportField('Total time', ReportFormatUtils.minutes(stats.totalMinutes)),
          ],
        ),
        ReportSection(
          title: 'Most common causes',
          bullets: mostCommon.map((CatalogFrequency c) => '${c.name}: ${c.count} times').toList(growable: false),
        ),
        ReportSection(
          title: 'Highest time by requirement',
          bullets: minutesByRequirement
              .map((RequirementMinutesRow r) =>
                  '${r.title}: ${ReportFormatUtils.minutes(r.minutes)} across ${r.eventCount} events')
              .toList(growable: false),
        ),
      ],
    );
  }
}
