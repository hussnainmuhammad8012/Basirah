/// Use case: build a [ReportDocument] for one optional cycle group (plan
/// section 7.12, report type 11: "Optional cycle group report", and
/// section 7.10, "Group metrics").
library;

import '../../../cycle_groups/domain/entities/cycle_group.dart';
import '../../../metrics/domain/usecases/analyze_craving_cycle_patterns_usecase.dart';
import '../../../metrics/domain/usecases/analyze_procrastination_cycle_patterns_usecase.dart';
import '../entities/report_document.dart';
import '../rendering/report_format_utils.dart';

class BuildCycleGroupReportUseCase {
  const BuildCycleGroupReportUseCase();

  /// [craving] and [procrastination] must already be pre-filtered to this
  /// group (i.e. computed by running the Phase 6 pattern-analysis use
  /// cases over cycles whose `cycleGroupId` matches [group.id]).
  ReportDocument call({
    required CycleGroup group,
    required CravingCyclePatternSummary craving,
    required ProcrastinationCyclePatternSummary procrastination,
  }) {
    return ReportDocument(
      title: 'Cycle Group Report \u2014 ${group.name}',
      subtitle: ReportFormatUtils.titleCaseFromCamel(group.groupType.name),
      generatedAt: DateTime.now(),
      sections: <ReportSection>[
        ReportSection(
          title: 'Group details',
          fields: <ReportField>[
            ReportField('Type', ReportFormatUtils.titleCaseFromCamel(group.groupType.name)),
            ReportField('Active', group.isActive ? 'yes' : 'no'),
            ReportField('Created', ReportFormatUtils.date(group.createdAt)),
          ],
          paragraphs: <String>[if (group.description != null) group.description!],
        ),
        ReportSection(
          title: 'Craving cycles in this group',
          fields: <ReportField>[
            ReportField('Total cycles', '${craving.totalCycles}'),
            ReportField('Total events', '${craving.totalEvents}'),
            ReportField('Survival ratio', ReportFormatUtils.percent(craving.survivalRatio)),
            ReportField('Failure ratio', ReportFormatUtils.percent(craving.failureRatio)),
          ],
        ),
        ReportSection(
          title: 'Procrastination cycles in this group',
          fields: <ReportField>[
            ReportField('Total cycles', '${procrastination.totalCycles}'),
            ReportField('Total events', '${procrastination.totalEvents}'),
            ReportField('Total minutes', ReportFormatUtils.minutes(procrastination.totalMinutes)),
          ],
        ),
      ],
    );
  }
}
