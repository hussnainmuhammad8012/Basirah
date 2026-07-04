/// Use case: build a [ReportDocument] summarizing craving patterns over a
/// date range (plan section 7.12, report type 8: "Craving pattern
/// report"). Content mirrors the Metrics dashboard's "Craving patterns"
/// section (plan section 7.11) so the exported report matches what the
/// user already sees in-app.
library;

import '../../../../core/database/daos/metrics_dao.dart';
import '../entities/report_document.dart';
import '../rendering/report_format_utils.dart';

class BuildCravingPatternReportUseCase {
  const BuildCravingPatternReportUseCase();

  ReportDocument call({
    required DateTime start,
    required DateTime endExclusive,
    required CravingOutcomeCounts outcomeCounts,
    required List<CatalogFrequency> mostCommon,
    required List<CatalogFrequency> mostFailed,
    required List<HourBucketCount> timeOfDayDistribution,
  }) {
    final List<HourBucketCount> sortedByCount = List<HourBucketCount>.of(timeOfDayDistribution)
      ..sort((HourBucketCount a, HourBucketCount b) => b.count.compareTo(a.count));

    return ReportDocument(
      title: 'Craving Pattern Report',
      subtitle: '${ReportFormatUtils.date(start)} to ${ReportFormatUtils.date(endExclusive)}',
      generatedAt: DateTime.now(),
      sections: <ReportSection>[
        ReportSection(
          title: 'Overview',
          fields: <ReportField>[
            ReportField('Total events', '${outcomeCounts.total}'),
            ReportField('Survived', '${outcomeCounts.survived}'),
            ReportField('Failed', '${outcomeCounts.failed}'),
            ReportField('Grey (unclear)', '${outcomeCounts.grey}'),
            ReportField('Survival ratio', ReportFormatUtils.percent(outcomeCounts.survivalRatio)),
          ],
        ),
        ReportSection(
          title: 'Most common cravings',
          bullets: mostCommon.map((CatalogFrequency c) => '${c.name}: ${c.count} times').toList(growable: false),
        ),
        ReportSection(
          title: 'Most often unresolved',
          bullets: mostFailed.map((CatalogFrequency c) => '${c.name}: ${c.count} times').toList(growable: false),
        ),
        ReportSection(
          title: 'Time of day',
          bullets: sortedByCount
              .take(5)
              .map((HourBucketCount b) => '${b.hour.toString().padLeft(2, '0')}:00 \u2014 ${b.count} events')
              .toList(growable: false),
        ),
      ],
    );
  }
}
