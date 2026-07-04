/// Use case: build a [ReportDocument] for cycle repetition analysis (plan
/// section 7.12, report type 10: "Cycle repetition report"). Reuses the
/// same pattern-analysis output the Metrics dashboard shows (plan section
/// 7.11, "Cycle repetition analysis").
library;

import '../../../metrics/domain/usecases/analyze_craving_cycle_patterns_usecase.dart';
import '../../../metrics/domain/usecases/analyze_procrastination_cycle_patterns_usecase.dart';
import '../entities/report_document.dart';
import '../rendering/report_format_utils.dart';

class BuildCycleRepetitionReportUseCase {
  const BuildCycleRepetitionReportUseCase();

  ReportDocument call({
    required DateTime start,
    required DateTime endExclusive,
    required CravingCyclePatternSummary craving,
    required ProcrastinationCyclePatternSummary procrastination,
  }) {
    return ReportDocument(
      title: 'Cycle Repetition Report',
      subtitle: '${ReportFormatUtils.date(start)} to ${ReportFormatUtils.date(endExclusive)}',
      generatedAt: DateTime.now(),
      sections: <ReportSection>[
        ReportSection(
          title: 'Craving cycles',
          fields: <ReportField>[
            ReportField('Total cycles', '${craving.totalCycles}'),
            ReportField('Resolved cycles', '${craving.resolvedCycles}'),
            ReportField('Average events per cycle', craving.averageEventsPerCycle.toStringAsFixed(1)),
            ReportField('Survival ratio', ReportFormatUtils.percent(craving.survivalRatio)),
            ReportField('Failure ratio', ReportFormatUtils.percent(craving.failureRatio)),
            ReportField('Shortest span', _durationLabel(craving.shortestSpan)),
            ReportField('Longest span', _durationLabel(craving.longestSpan)),
          ],
          bullets: craving.mostRepeatedCatalogItems
              .map((CatalogRepetitionStats c) =>
                  '${c.name}: ${c.cycleCount} cycles, ${c.totalEvents} events, '
                  '${ReportFormatUtils.percent(c.failureRatio)} unresolved')
              .toList(growable: false),
        ),
        ReportSection(
          title: 'Procrastination cycles',
          fields: <ReportField>[
            ReportField('Total cycles', '${procrastination.totalCycles}'),
            ReportField('Resolved cycles', '${procrastination.resolvedCycles}'),
            ReportField('Average events per cycle', procrastination.averageEventsPerCycle.toStringAsFixed(1)),
            ReportField(
              'Average minutes per cycle',
              ReportFormatUtils.minutes(procrastination.averageMinutesPerCycle.round()),
            ),
            ReportField('Longest single event', ReportFormatUtils.minutes(procrastination.longestSingleEventMinutes)),
          ],
          bullets: procrastination.mostRepeatedCatalogItems
              .map((ProcrastinationCatalogRepetitionStats c) =>
                  '${c.name}: ${c.cycleCount} cycles, ${ReportFormatUtils.minutes(c.totalMinutes)} total')
              .toList(growable: false),
        ),
        ReportSection(
          title: 'By cycle group',
          subsections: <ReportSection>[
            ...craving.byCycleGroup.map(
              (CycleGroupPatternStats g) => ReportSection(
                title: '${g.name} (craving)',
                fields: <ReportField>[
                  ReportField('Cycles', '${g.cycleCount}'),
                  ReportField('Events', '${g.totalEvents}'),
                  ReportField('Failure ratio', ReportFormatUtils.percent(g.failureRatio)),
                ],
              ),
            ),
            ...procrastination.byCycleGroup.map(
              (ProcrastinationCycleGroupPatternStats g) => ReportSection(
                title: '${g.name} (procrastination)',
                fields: <ReportField>[
                  ReportField('Cycles', '${g.cycleCount}'),
                  ReportField('Events', '${g.totalEvents}'),
                  ReportField('Total minutes', ReportFormatUtils.minutes(g.totalMinutes)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _durationLabel(Duration? duration) {
    if (duration == null) {
      return 'not enough data';
    }
    return ReportFormatUtils.minutes(duration.inMinutes);
  }
}
