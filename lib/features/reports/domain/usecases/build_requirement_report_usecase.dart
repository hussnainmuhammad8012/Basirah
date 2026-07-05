/// Use case: build a [ReportDocument] for one requirement (plan section
/// 7.12, "Requirement report contents").
library;

import '../../../../core/utils/delta_text_codec.dart';
import '../../../craving_logs/domain/entities/craving_cycle.dart';
import '../../../craving_logs/domain/entities/craving_event.dart';
import '../../../day_planning/domain/entities/work_entry.dart';
import 'report_details_helper.dart';
import '../../../procrastination_logs/domain/entities/procrastination_cycle.dart';
import '../../../procrastination_logs/domain/entities/procrastination_event.dart';
import '../../../requirements/domain/entities/requirement.dart';
import '../../../day_to_day_tasks/domain/entities/day_to_day_task_assignment.dart';
import '../entities/report_document.dart';
import '../rendering/report_format_utils.dart';

class BuildRequirementReportUseCase {
  const BuildRequirementReportUseCase();

  ReportDocument call({
    required Requirement requirement,
    Requirement? parent,
    required List<Requirement> children,
    required List<WorkEntry> workEntries,
    required List<CravingEvent> cravingEvents,
    required List<CravingCycle> cravingCycles,
    required List<ProcrastinationEvent> procrastinationEvents,
    required List<ProcrastinationCycle> procrastinationCycles,
    Map<String, List<DayToDayTaskAssignment>> dayTasksByPlanId = const <String, List<DayToDayTaskAssignment>>{},
    Map<String, String> daySummariesByPlanId = const <String, String>{},
    Map<String, String> cravingCatalogNames = const <String, String>{},
    Map<String, String> procrastinationCatalogNames = const <String, String>{},
  }) {
    final int totalMinutes = workEntries.fold(0, (int sum, WorkEntry w) => sum + (w.workedMinutes ?? 0));
    final List<int> qualityRatings = workEntries.map((WorkEntry w) => w.qualityRating).whereType<int>().toList();
    final double? averageQuality =
        qualityRatings.isEmpty ? null : qualityRatings.reduce((int a, int b) => a + b) / qualityRatings.length;

    return ReportDocument(
      title: 'Requirement Report \u2014 ${requirement.title}',
      subtitle: ReportFormatUtils.titleCaseFromCamel(requirement.status.name),
      generatedAt: DateTime.now(),
      sections: <ReportSection>[
        ReportSection(
          title: 'Requirement details',
          fields: <ReportField>[
            ReportField('Status', ReportFormatUtils.titleCaseFromCamel(requirement.status.name)),
            ReportField('Parent requirement', parent?.title ?? 'none (top-level)'),
            ReportField('Sub-requirements', '${children.length}'),
            ReportField('Start', ReportFormatUtils.date(requirement.expectedStartAt)),
            ReportField('Target end', ReportFormatUtils.date(requirement.expectedEndAt)),
            ReportField('Completed at', ReportFormatUtils.date(requirement.completedAt)),
            if (requirement.importanceRating != null)
              ReportField('Importance', ReportFormatUtils.rating(requirement.importanceRating)),
          ],
          paragraphs: <String>[
            if (requirement.description != null) DeltaTextCodec.decodeToPlainText(requirement.description) ?? '',
            if (requirement.whyFits != null) 'Why this fits: ${DeltaTextCodec.decodeToPlainText(requirement.whyFits) ?? ""}',
          ],
        ),
        ReportSection(
          title: 'Sub-requirements',
          bullets: children
              .map((Requirement c) => '${c.title} \u2014 ${ReportFormatUtils.titleCaseFromCamel(c.status.name)}')
              .toList(growable: false),
        ),
        ReportSection(
          title: 'Time invested',
          fields: <ReportField>[
            ReportField('Total worked time', ReportFormatUtils.minutes(totalMinutes)),
            if (averageQuality != null)
              ReportField('Average quality of time', ReportFormatUtils.rating(averageQuality.round())),
          ],
        ),
        ReportSection(
          title: 'Daily habits on work days',
          subsections: workEntries.map((WorkEntry w) {
            final String dateStr = ReportFormatUtils.date(w.startedAt);
            final List<DayToDayTaskAssignment> tasks = dayTasksByPlanId[w.dayPlanId] ?? const <DayToDayTaskAssignment>[];
            final List<String> bullets = tasks.isEmpty
                ? const <String>['No day-to-day tasks tracked on this day.']
                : tasks
                    .map((DayToDayTaskAssignment a) =>
                        '${a.title} \u2014 ${ReportFormatUtils.titleCaseFromCamel(a.status.name)}'
                        '${a.justification != null ? ": ${a.justification}" : ""}')
                    .toList();

            final String? rawSummary = daySummariesByPlanId[w.dayPlanId];
            final String? decodedSummary = rawSummary != null ? DeltaTextCodec.decodeToPlainText(rawSummary) : null;

            return ReportSection(
              title: '$dateStr \u2014 worked ${ReportFormatUtils.minutes(w.workedMinutes)}',
              paragraphs: <String>[
                if (decodedSummary != null && decodedSummary.trim().isNotEmpty) 'Day Summary: $decodedSummary',
              ],
              bullets: bullets,
            );
          }).toList(),
        ),
        if (cravingEvents.isNotEmpty)
          ReportDetailsHelper.buildDetailedCravingsSection(cravingEvents, cravingCatalogNames),
        if (procrastinationEvents.isNotEmpty)
          ReportDetailsHelper.buildDetailedProcrastinationSection(procrastinationEvents, procrastinationCatalogNames),
        ReportSection(
          title: 'Lessons',
          paragraphs: <String>[
            if (requirement.overallExperience != null) 'Overall experience: ${requirement.overallExperience}',
            if (requirement.lessons != null) 'Lessons: ${requirement.lessons}',
          ],
        ),
      ],
    );
  }
}
