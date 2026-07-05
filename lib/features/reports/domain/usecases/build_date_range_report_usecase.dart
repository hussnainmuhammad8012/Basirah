/// Use case: build a [ReportDocument] covering a date range (plan section
/// 7.12, "Weekly/monthly/yearly report contents"). Also used for the
/// "custom date range" report type — the content shape is identical, only
/// the title/range differ.
library;

import '../../../../core/database/daos/metrics_dao.dart';
import '../../../../core/utils/delta_text_codec.dart';
import '../../../craving_logs/domain/entities/craving_event.dart';
import '../../../day_planning/domain/entities/day_commitment.dart';
import '../../../day_planning/domain/entities/day_plan.dart';
import '../../../day_planning/domain/entities/day_target.dart';
import 'report_details_helper.dart';
import '../../../metrics/domain/usecases/analyze_craving_cycle_patterns_usecase.dart';
import '../../../metrics/domain/usecases/analyze_procrastination_cycle_patterns_usecase.dart';
import '../../../procrastination_logs/domain/entities/procrastination_event.dart';
import '../../../day_to_day_tasks/domain/entities/day_to_day_task_assignment.dart';
import '../entities/report_document.dart';
import '../rendering/report_format_utils.dart';

class BuildDateRangeReportUseCase {
  const BuildDateRangeReportUseCase();

  ReportDocument call({
    required String title,
    required DateTime start,
    required DateTime endExclusive,
    required List<DayPlan> dayPlans,
    required List<DayTarget> dayTargets,
    required List<DayCommitment> dayCommitments,
    required List<CravingEvent> cravingEvents,
    required List<ProcrastinationEvent> procrastinationEvents,
    required CravingCyclePatternSummary cravingCyclePatterns,
    required ProcrastinationCyclePatternSummary procrastinationCyclePatterns,
    required List<CatalogFrequency> mostCommonCravingCatalog,
    required List<CatalogFrequency> mostCommonProcrastinationCatalog,
    List<DayToDayTaskAssignment> dayToDayTasks = const <DayToDayTaskAssignment>[],
    Map<String, String> goalTitles = const <String, String>{},
    Map<String, String> requirementTitles = const <String, String>{},
    Map<String, String> cravingCatalogNames = const <String, String>{},
    Map<String, String> procrastinationCatalogNames = const <String, String>{},
  }) {
    final int plannedMinutes = dayTargets.fold(0, (int sum, DayTarget t) => sum + (t.plannedMinutes ?? 0));
    final int actualMinutes = dayTargets.fold(0, (int sum, DayTarget t) => sum + (t.actualMinutes ?? 0));

    final Set<String> goalIds = dayTargets.map((DayTarget t) => t.goalId).whereType<String>().toSet();
    final Set<String> requirementIds =
        dayTargets.map((DayTarget t) => t.requirementId).whereType<String>().toSet();

    final int doneCommitments =
        dayCommitments.where((DayCommitment c) => c.status == CommitmentStatus.done).length;

    final List<String> triggerFrequencyLines = _topFreeTextValues(
      cravingEvents.map((CravingEvent e) => e.trigger).whereType<String>(),
    );
    final List<String> recoveryStrategyLines = <String>[
      ...cravingEvents.map((CravingEvent e) => e.whatHelped).whereType<String>(),
      ...procrastinationEvents.map((ProcrastinationEvent e) => e.whatFixedIt).whereType<String>(),
    ];
    final List<String> lessonLines =
        dayPlans.map((DayPlan d) => d.reflection).whereType<String>().toList(growable: false);

    // Aggregate day-to-day tasks
    final Map<String, Map<DayToDayTaskStatus, int>> taskAggregates = <String, Map<DayToDayTaskStatus, int>>{};
    for (final DayToDayTaskAssignment a in dayToDayTasks) {
      final String title = a.title;
      final Map<DayToDayTaskStatus, int> counts = taskAggregates.putIfAbsent(
        title,
        () => <DayToDayTaskStatus, int>{
          DayToDayTaskStatus.followed: 0,
          DayToDayTaskStatus.partiallyFollowed: 0,
          DayToDayTaskStatus.skipped: 0,
          DayToDayTaskStatus.didNotFollow: 0,
        },
      );
      if (counts.containsKey(a.status)) {
        counts[a.status] = counts[a.status]! + 1;
      }
    }

    final List<String> taskSummaryLines = <String>[];
    taskAggregates.forEach((String title, Map<DayToDayTaskStatus, int> counts) {
      final int followed = counts[DayToDayTaskStatus.followed] ?? 0;
      final int partial = counts[DayToDayTaskStatus.partiallyFollowed] ?? 0;
      final int skipped = counts[DayToDayTaskStatus.skipped] ?? 0;
      final int didNotFollow = counts[DayToDayTaskStatus.didNotFollow] ?? 0;
      final int total = followed + partial + skipped + didNotFollow;

      if (total > 0) {
        final List<String> parts = <String>[];
        if (followed > 0) {
          parts.add('Followed: $followed');
        }
        if (partial > 0) {
          parts.add('Partially: $partial');
        }
        if (skipped > 0) {
          parts.add('Skipped: $skipped');
        }
        if (didNotFollow > 0) {
          parts.add('Did not follow: $didNotFollow');
        }
        taskSummaryLines.add('$title ($total times) \u2014 ${parts.join(", ")}');
      }
    });

    final List<String> summaryLines = dayPlans
        .where((DayPlan d) => d.summary != null && d.summary!.trim().isNotEmpty)
        .map((DayPlan d) {
          final String dateStr = ReportFormatUtils.date(d.localDate);
          final String? summaryText = DeltaTextCodec.decodeToPlainText(d.summary);
          return '$dateStr: ${summaryText ?? ""}';
        })
        .where((String line) => line.split(': ').last.trim().isNotEmpty)
        .toList(growable: false);

    return ReportDocument(
      title: title,
      subtitle: '${ReportFormatUtils.date(start)} to ${ReportFormatUtils.date(endExclusive)}',
      generatedAt: DateTime.now(),
      sections: <ReportSection>[
        ReportSection(
          title: 'Summary',
          fields: <ReportField>[
            ReportField('Days planned', '${dayPlans.length}'),
            ReportField('Goals worked on', '${goalIds.length}'),
            ReportField('Requirements worked on', '${requirementIds.length}'),
            ReportField('Total planned time', ReportFormatUtils.minutes(plannedMinutes)),
            ReportField('Total worked time', ReportFormatUtils.minutes(actualMinutes)),
            ReportField(
              'Daily commitments completed',
              '$doneCommitments of ${dayCommitments.length}',
            ),
          ],
        ),
        ReportSection(
          title: 'Goals worked on',
          bullets: goalIds.map((String id) => goalTitles[id] ?? id).toList(growable: false),
        ),
        ReportSection(
          title: 'Requirements worked on',
          bullets: requirementIds.map((String id) => requirementTitles[id] ?? id).toList(growable: false),
        ),
        ReportSection(
          title: 'Day-to-day Tasks summary',
          bullets: taskSummaryLines.isEmpty ? const <String>['No day-to-day tasks tracked.'] : taskSummaryLines,
        ),
        ReportSection(
          title: 'Craving patterns',
          fields: <ReportField>[
            ReportField('Events logged', '${cravingEvents.length}'),
            ReportField('Cycles', '${cravingCyclePatterns.totalCycles}'),
            ReportField('Survival ratio', ReportFormatUtils.percent(cravingCyclePatterns.survivalRatio)),
          ],
          bullets: <String>[
            'Most common: ${_catalogLines(mostCommonCravingCatalog).join('; ')}',
            if (cravingCyclePatterns.mostRepeatedCatalogItems.isNotEmpty)
              'Most repeated cycle trigger: ${cravingCyclePatterns.mostRepeatedCatalogItems.first.name} '
                  '(${cravingCyclePatterns.mostRepeatedCatalogItems.first.cycleCount} cycles)',
          ],
        ),
        ReportSection(
          title: 'Procrastination patterns',
          fields: <ReportField>[
            ReportField('Events logged', '${procrastinationEvents.length}'),
            ReportField('Cycles', '${procrastinationCyclePatterns.totalCycles}'),
            ReportField(
              'Average minutes per cycle',
              ReportFormatUtils.minutes(procrastinationCyclePatterns.averageMinutesPerCycle.round()),
            ),
          ],
          bullets: <String>[
            'Most common cause: ${_catalogLines(mostCommonProcrastinationCatalog).join('; ')}',
            if (procrastinationCyclePatterns.mostRepeatedCatalogItems.isNotEmpty)
              'Most repeated cycle: ${procrastinationCyclePatterns.mostRepeatedCatalogItems.first.name} '
                  '(${procrastinationCyclePatterns.mostRepeatedCatalogItems.first.cycleCount} cycles)',
          ],
        ),
        ReportSection(title: 'Repeated triggers', bullets: triggerFrequencyLines),
        ReportSection(title: 'Best recovery strategies', bullets: recoveryStrategyLines),
        ReportSection(title: 'Major lessons', bullets: lessonLines),
        if (summaryLines.isNotEmpty)
          ReportSection(title: 'Daily summaries', bullets: summaryLines),
        if (cravingEvents.isNotEmpty)
          ReportDetailsHelper.buildDetailedCravingsSection(cravingEvents, cravingCatalogNames),
        if (procrastinationEvents.isNotEmpty)
          ReportDetailsHelper.buildDetailedProcrastinationSection(procrastinationEvents, procrastinationCatalogNames),
      ],
    );
  }

  List<String> _catalogLines(List<CatalogFrequency> items) {
    if (items.isEmpty) {
      return <String>['none logged'];
    }
    return items.map((CatalogFrequency c) => '${c.name} (${c.count}x)').toList(growable: false);
  }

  List<String> _topFreeTextValues(Iterable<String> values, {int limit = 5}) {
    final Map<String, int> counts = <String, int>{};
    for (final String value in values) {
      counts[value] = (counts[value] ?? 0) + 1;
    }
    final List<MapEntry<String, int>> entries = counts.entries.toList()
      ..sort((MapEntry<String, int> a, MapEntry<String, int> b) => b.value.compareTo(a.value));
    return entries.take(limit).map((MapEntry<String, int> e) => '${e.key} (${e.value}x)').toList(growable: false);
  }
}
