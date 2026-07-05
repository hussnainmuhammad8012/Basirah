/// Use case: build a [ReportDocument] for one day (plan section 7.12,
/// "Daily report contents").
///
/// Pure function over already-fetched, already-mapped domain entities —
/// no database access here. The caller (a Riverpod provider) is
/// responsible for fetching the day plan plus everything linked to it and
/// mapping catalog/goal/requirement ids to display names.
library;

import '../../../../core/utils/delta_text_codec.dart';
import '../../../craving_logs/domain/entities/craving_cycle.dart';
import '../../../craving_logs/domain/entities/craving_event.dart';
import '../../../day_planning/domain/entities/day_commitment.dart';
import '../../../day_planning/domain/entities/day_plan.dart';
import '../../../day_planning/domain/entities/day_target.dart';
import '../../../day_planning/domain/entities/work_entry.dart';
import '../../../day_to_day_tasks/domain/entities/day_to_day_task_assignment.dart';
import '../../../procrastination_logs/domain/entities/procrastination_cycle.dart';
import '../../../procrastination_logs/domain/entities/procrastination_event.dart';
import '../entities/report_document.dart';
import '../rendering/report_format_utils.dart';

class BuildDailyReportUseCase {
  const BuildDailyReportUseCase();

  ReportDocument call({
    required DayPlan dayPlan,
    required List<DayTarget> targets,
    required List<DayCommitment> commitments,
    required List<WorkEntry> workEntries,
    required List<CravingEvent> cravingEvents,
    required List<CravingCycle> cravingCycles,
    required List<ProcrastinationEvent> procrastinationEvents,
    required List<ProcrastinationCycle> procrastinationCycles,
    List<DayToDayTaskAssignment> dayToDayTasks = const <DayToDayTaskAssignment>[],
    Map<String, String> goalTitles = const <String, String>{},
    Map<String, String> requirementTitles = const <String, String>{},
    Map<String, String> cravingCatalogNames = const <String, String>{},
    Map<String, String> procrastinationCatalogNames = const <String, String>{},
    Map<String, List<String>> cravingEventImagePaths = const <String, List<String>>{},
    Map<String, List<String>> procrastinationEventImagePaths = const <String, List<String>>{},
  }) {
    final int plannedMinutes =
        targets.fold(0, (int sum, DayTarget t) => sum + (t.plannedMinutes ?? 0));
    final int actualMinutes =
        targets.fold(0, (int sum, DayTarget t) => sum + (t.actualMinutes ?? 0));
    final List<int> qualityRatings = <int>[
      ...targets.map((DayTarget t) => t.qualityRating).whereType<int>(),
      ...workEntries.map((WorkEntry w) => w.qualityRating).whereType<int>(),
    ];
    final double? averageQuality =
        qualityRatings.isEmpty ? null : qualityRatings.reduce((int a, int b) => a + b) / qualityRatings.length;

    String ownerLabel(String? goalId, String? requirementId) {
      if (requirementId != null) {
        return requirementTitles[requirementId] ?? 'Requirement';
      }
      if (goalId != null) {
        return goalTitles[goalId] ?? 'Goal';
      }
      return 'Unassigned';
    }

    final String? plainSummary = DeltaTextCodec.decodeToPlainText(dayPlan.summary);

    return ReportDocument(
      title: 'Daily Report \u2014 ${ReportFormatUtils.date(dayPlan.localDate)}',
      subtitle: ReportFormatUtils.titleCaseFromCamel(dayPlan.dayType.name),
      generatedAt: DateTime.now(),
      sections: <ReportSection>[
        ReportSection(
          title: 'Overview',
          fields: <ReportField>[
            ReportField('Day type', ReportFormatUtils.titleCaseFromCamel(dayPlan.dayType.name)),
            ReportField('Status', ReportFormatUtils.titleCaseFromCamel(dayPlan.status.name)),
            ReportField('Planned start', ReportFormatUtils.dateTime(dayPlan.plannedStartAt)),
            ReportField('End of day', ReportFormatUtils.dateTime(dayPlan.endOfDayAt)),
            ReportField('Planned time', ReportFormatUtils.minutes(plannedMinutes)),
            ReportField('Actual time', ReportFormatUtils.minutes(actualMinutes)),
            if (averageQuality != null)
              ReportField('Average quality of time', ReportFormatUtils.rating(averageQuality.round())),
          ],
        ),
        if (plainSummary != null && plainSummary.trim().isNotEmpty)
          ReportSection(
            title: 'Summary of the day',
            paragraphs: <String>[plainSummary],
          ),
        ReportSection(
          title: 'Commitments',
          bullets: commitments
              .map((DayCommitment c) =>
                  '${c.title} \u2014 ${ReportFormatUtils.titleCaseFromCamel(c.status.name)}'
                  '${c.resultNote != null ? ': ${c.resultNote}' : ''}')
              .toList(growable: false),
        ),
        ReportSection(
          title: 'Work entries',
          bullets: workEntries
              .map((WorkEntry w) =>
                  '${ownerLabel(w.goalId, w.requirementId)}: ${ReportFormatUtils.minutes(w.workedMinutes)}'
                  '${w.qualityRating != null ? ' (quality ${ReportFormatUtils.rating(w.qualityRating)})' : ''}'
                  '${w.whatWorkedOn != null ? ' \u2014 ${w.whatWorkedOn}' : ''}')
              .toList(growable: false),
        ),
        ReportSection(
          title: 'Day-to-day Tasks',
          bullets: dayToDayTasks
              .map((DayToDayTaskAssignment a) =>
                  '${a.title} \u2014 ${ReportFormatUtils.titleCaseFromCamel(a.status.name)}'
                  '${a.justification != null ? ': ${a.justification}' : ''}')
              .toList(growable: false),
        ),
        ReportSection(
          title: 'Cravings',
          fields: <ReportField>[
            ReportField('Events logged', '${cravingEvents.length}'),
            ReportField('Cycles', '${cravingCycles.length}'),
          ],
          subsections: cravingEvents.map((CravingEvent e) {
            final List<String> details = <String>[];
            if (e.locationText != null) {
              details.add('Location/Context: ${e.locationText}');
            }
            if (e.environment != null) {
              final String env = (DeltaTextCodec.decodeToPlainText(e.environment) ?? '').trim();
              if (env.isNotEmpty) {
                details.add('Environment details: $env');
              }
            }
            if (e.trigger != null) {
              final String trig = (DeltaTextCodec.decodeToPlainText(e.trigger) ?? '').trim();
              if (trig.isNotEmpty) {
                details.add('Trigger: $trig');
              }
            }
            if (e.experience != null) {
              final String exp = (DeltaTextCodec.decodeToPlainText(e.experience) ?? '').trim();
              if (exp.isNotEmpty) {
                details.add('Experience: $exp');
              }
            }
            if (e.whatHappened != null) {
              final String wh = (DeltaTextCodec.decodeToPlainText(e.whatHappened) ?? '').trim();
              if (wh.isNotEmpty) {
                details.add('What happened: $wh');
              }
            }
            if (e.whatHelped != null) {
              final String whp = (DeltaTextCodec.decodeToPlainText(e.whatHelped) ?? '').trim();
              if (whp.isNotEmpty) {
                details.add('What helped: $whp');
              }
            }
            if (e.whatMadeWorse != null) {
              final String wmw = (DeltaTextCodec.decodeToPlainText(e.whatMadeWorse) ?? '').trim();
              if (wmw.isNotEmpty) {
                details.add('What made it worse: $wmw');
              }
            }

            return ReportSection(
              title: '${cravingCatalogNames[e.cravingCatalogId] ?? e.freeTextName ?? "Craving"} at ${ReportFormatUtils.dateTime(e.occurredAt)}',
              fields: <ReportField>[
                ReportField('Intensity', '${e.intensityRating ?? "-"}/10'),
                ReportField('Outcome', ReportFormatUtils.titleCaseFromCamel(e.outcome.name)),
                ReportField('Cause', ReportFormatUtils.titleCaseFromCamel(e.causeType.name)),
              ],
              bullets: details,
              imagePaths: cravingEventImagePaths[e.id] ?? const <String>[],
            );
          }).toList(),
        ),
        ReportSection(
          title: 'Procrastination',
          fields: <ReportField>[
            ReportField('Events logged', '${procrastinationEvents.length}'),
            ReportField('Cycles', '${procrastinationCycles.length}'),
          ],
          subsections: procrastinationEvents.map((ProcrastinationEvent e) {
            final List<String> details = <String>[];
            if (e.requirementPart != null) {
              final String part = (DeltaTextCodec.decodeToPlainText(e.requirementPart) ?? '').trim();
              if (part.isNotEmpty) {
                details.add('Delayed requirement part: $part');
              }
            }
            if (e.whyThisPartCausedDelay != null) {
              final String why = (DeltaTextCodec.decodeToPlainText(e.whyThisPartCausedDelay) ?? '').trim();
              if (why.isNotEmpty) {
                details.add('Why: $why');
              }
            }
            if (e.emotionalState != null) {
              details.add('Emotional state: ${e.emotionalState}');
            }
            if (e.whatFixedIt != null) {
              final String fix = (DeltaTextCodec.decodeToPlainText(e.whatFixedIt) ?? '').trim();
              if (fix.isNotEmpty) {
                details.add('What fixed it: $fix');
              }
            }
            if (e.howReturned != null) {
              final String ret = (DeltaTextCodec.decodeToPlainText(e.howReturned) ?? '').trim();
              if (ret.isNotEmpty) {
                details.add('How returned: $ret');
              }
            }
            if (e.note != null) {
              final String n = (DeltaTextCodec.decodeToPlainText(e.note) ?? '').trim();
              if (n.isNotEmpty) {
                details.add('Notes: $n');
              }
            }

            return ReportSection(
              title: '${procrastinationCatalogNames[e.procrastinationCatalogId] ?? "Procrastination"} at ${ReportFormatUtils.dateTime(e.startedAt)}',
              fields: <ReportField>[
                ReportField('Duration', '${e.durationMinutes ?? "-"} min'),
                ReportField('Outcome', ReportFormatUtils.titleCaseFromCamel(e.outcome.name)),
                ReportField('Difficulty', '${e.difficultyRating ?? "-"}/10'),
                ReportField('Clarity', '${e.clarityRating ?? "-"}/10'),
                ReportField('Energy', '${e.energyRating ?? "-"}/10'),
              ],
              bullets: details,
              imagePaths: procrastinationEventImagePaths[e.id] ?? const <String>[],
            );
          }).toList(),
        ),
        ReportSection(
          title: 'Lessons and tomorrow',
          paragraphs: <String>[
            if (dayPlan.reflection != null) 'Reflection: ${dayPlan.reflection}',
            if (dayPlan.tomorrowRisk != null) 'Tomorrow risk: ${dayPlan.tomorrowRisk}',
          ],
        ),
      ],
    );
  }
}
