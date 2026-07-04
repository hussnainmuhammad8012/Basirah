/// Use case: build a [ReportDocument] for one goal (plan section 7.12,
/// "Goal report contents").
library;

import '../../../craving_logs/domain/entities/craving_cycle.dart';
import '../../../craving_logs/domain/entities/craving_event.dart';
import '../../../day_planning/domain/entities/work_entry.dart';
import '../../../goals/domain/entities/goal.dart';
import '../../../procrastination_logs/domain/entities/procrastination_cycle.dart';
import '../../../procrastination_logs/domain/entities/procrastination_event.dart';
import '../../../requirements/domain/entities/requirement.dart';
import '../entities/report_document.dart';
import '../rendering/report_format_utils.dart';

class BuildGoalReportUseCase {
  const BuildGoalReportUseCase();

  ReportDocument call({
    required Goal goal,
    required List<Requirement> requirements,
    required List<WorkEntry> workEntries,
    required List<CravingEvent> cravingEvents,
    required List<CravingCycle> cravingCycles,
    required List<ProcrastinationEvent> procrastinationEvents,
    required List<ProcrastinationCycle> procrastinationCycles,
    Map<String, String> cravingCatalogNames = const <String, String>{},
    Map<String, String> procrastinationCatalogNames = const <String, String>{},
  }) {
    final int totalMinutes = workEntries.fold(0, (int sum, WorkEntry w) => sum + (w.workedMinutes ?? 0));
    final Set<DateTime> daysWorked = workEntries
        .map((WorkEntry w) => w.startedAt)
        .whereType<DateTime>()
        .map((DateTime d) => DateTime(d.year, d.month, d.day))
        .toSet();

    return ReportDocument(
      title: 'Goal Report \u2014 ${goal.title}',
      subtitle: ReportFormatUtils.titleCaseFromCamel(goal.status.name),
      generatedAt: DateTime.now(),
      sections: <ReportSection>[
        ReportSection(
          title: 'Goal details',
          fields: <ReportField>[
            ReportField('Status', ReportFormatUtils.titleCaseFromCamel(goal.status.name)),
            ReportField('Start', ReportFormatUtils.date(goal.expectedStartAt)),
            ReportField('Target end', ReportFormatUtils.date(goal.expectedEndAt)),
            ReportField('Completed at', ReportFormatUtils.date(goal.completedAt)),
          ],
          paragraphs: <String>[
            if (goal.description != null) goal.description!,
            if (goal.why != null) 'Why: ${goal.why}',
            if (goal.fulfillmentPlan != null) 'Fulfillment plan: ${goal.fulfillmentPlan}',
          ],
        ),
        ReportSection(
          title: 'Requirements',
          fields: <ReportField>[ReportField('Total', '${requirements.length}')],
          subsections: requirements
              .map(
                (Requirement r) => ReportSection(
                  title: r.title,
                  fields: <ReportField>[
                    ReportField('Status', ReportFormatUtils.titleCaseFromCamel(r.status.name)),
                    if (r.parentRequirementId != null) const ReportField('Nested', 'yes (sub-requirement)'),
                    if (r.importanceRating != null)
                      ReportField('Importance', ReportFormatUtils.rating(r.importanceRating)),
                  ],
                  paragraphs: <String>[if (r.description != null) r.description!],
                ),
              )
              .toList(growable: false),
        ),
        ReportSection(
          title: 'Time invested',
          fields: <ReportField>[
            ReportField('Total worked time', ReportFormatUtils.minutes(totalMinutes)),
            ReportField('Days with work logged', '${daysWorked.length}'),
          ],
        ),
        ReportSection(
          title: 'Cravings linked to this goal',
          fields: <ReportField>[
            ReportField('Events', '${cravingEvents.length}'),
            ReportField('Cycles', '${cravingCycles.length}'),
          ],
          bullets: cravingEvents
              .map((CravingEvent e) =>
                  '${cravingCatalogNames[e.cravingCatalogId] ?? e.freeTextName ?? 'Craving'} \u2014 '
                  '${ReportFormatUtils.titleCaseFromCamel(e.outcome.name)} (${ReportFormatUtils.dateTime(e.occurredAt)})')
              .toList(growable: false),
        ),
        ReportSection(
          title: 'Procrastination linked to this goal',
          fields: <ReportField>[
            ReportField('Events', '${procrastinationEvents.length}'),
            ReportField('Cycles', '${procrastinationCycles.length}'),
          ],
          bullets: procrastinationEvents
              .map((ProcrastinationEvent e) =>
                  '${procrastinationCatalogNames[e.procrastinationCatalogId] ?? 'Procrastination'} \u2014 '
                  '${ReportFormatUtils.minutes(e.durationMinutes)} (${ReportFormatUtils.dateTime(e.startedAt)})')
              .toList(growable: false),
        ),
        ReportSection(
          title: 'Final result and lessons',
          paragraphs: <String>[
            if (goal.finalResult != null) 'Final result: ${goal.finalResult}',
            if (goal.lessons != null) 'Lessons: ${goal.lessons}',
            if (goal.mistakesToAvoid != null) 'Mistakes to avoid: ${goal.mistakesToAvoid}',
            if (goal.futureImprovements != null) 'Future improvements: ${goal.futureImprovements}',
          ],
        ),
      ],
    );
  }
}
