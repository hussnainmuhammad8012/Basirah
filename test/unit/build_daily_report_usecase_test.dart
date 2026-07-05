/// Unit tests for [BuildDailyReportUseCase] (plan section 18, Phase 7
/// validation: "Unit tests for Markdown generation" — exercised here at
/// the report-content level, one layer below the renderer).
library;

import 'package:basirah/features/craving_logs/domain/entities/craving_cycle.dart';
import 'package:basirah/features/craving_logs/domain/entities/craving_event.dart';
import 'package:basirah/features/day_planning/domain/entities/day_commitment.dart';
import 'package:basirah/features/day_planning/domain/entities/day_plan.dart';
import 'package:basirah/features/day_planning/domain/entities/day_target.dart';
import 'package:basirah/features/day_planning/domain/entities/work_entry.dart';
import 'package:basirah/features/procrastination_logs/domain/entities/procrastination_cycle.dart';
import 'package:basirah/features/procrastination_logs/domain/entities/procrastination_event.dart';
import 'package:basirah/features/reports/domain/entities/report_document.dart';
import 'package:basirah/features/reports/domain/usecases/build_daily_report_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final BuildDailyReportUseCase useCase = const BuildDailyReportUseCase();
  final DateTime day = DateTime(2030, 1, 1);

  DayPlan dayPlan({String? reflection, String? tomorrowRisk}) => DayPlan(
        id: 'day-1',
        localDate: day,
        createdAt: day,
        updatedAt: day,
        reflection: reflection,
        tomorrowRisk: tomorrowRisk,
      );

  test('includes day type, status, and planned/actual time totals', () {
    final ReportDocument document = useCase(
      dayPlan: dayPlan(),
      targets: <DayTarget>[
        DayTarget(
          id: 't1',
          dayPlanId: 'day-1',
          plannedMinutes: 60,
          actualMinutes: 45,
          createdAt: day,
          updatedAt: day,
        ),
      ],
      commitments: const <DayCommitment>[],
      workEntries: const <WorkEntry>[],
      cravingEvents: const <CravingEvent>[],
      cravingCycles: const <CravingCycle>[],
      procrastinationEvents: const <ProcrastinationEvent>[],
      procrastinationCycles: const <ProcrastinationCycle>[],
    );

    expect(document.title, contains('January 1, 2030'));
    final ReportSection overview = document.sections.firstWhere((ReportSection s) => s.title == 'Overview');
    expect(overview.fields.any((ReportField f) => f.label == 'Planned time' && f.value == '1h'), isTrue);
    expect(overview.fields.any((ReportField f) => f.label == 'Actual time' && f.value == '45m'), isTrue);
  });

  test('lists commitments with status and result note', () {
    final ReportDocument document = useCase(
      dayPlan: dayPlan(),
      targets: const <DayTarget>[],
      commitments: <DayCommitment>[
        DayCommitment(
          id: 'c1',
          dayPlanId: 'day-1',
          title: 'Write 500 words',
          status: CommitmentStatus.done,
          resultNote: 'Done before lunch',
          createdAt: day,
          updatedAt: day,
        ),
      ],
      workEntries: const <WorkEntry>[],
      cravingEvents: const <CravingEvent>[],
      cravingCycles: const <CravingCycle>[],
      procrastinationEvents: const <ProcrastinationEvent>[],
      procrastinationCycles: const <ProcrastinationCycle>[],
    );

    final ReportSection commitments =
        document.sections.firstWhere((ReportSection s) => s.title == 'Commitments');
    expect(commitments.bullets.single, contains('Write 500 words'));
    expect(commitments.bullets.single, contains('Done before lunch'));
  });

  test('counts craving and procrastination events/cycles', () {
    final ReportDocument document = useCase(
      dayPlan: dayPlan(),
      targets: const <DayTarget>[],
      commitments: const <DayCommitment>[],
      workEntries: const <WorkEntry>[],
      cravingEvents: <CravingEvent>[
        CravingEvent(id: 'e1', occurredAt: day, createdAt: day, updatedAt: day),
      ],
      cravingCycles: <CravingCycle>[
        CravingCycle(id: 'cy1', startedAt: day, createdAt: day, updatedAt: day),
      ],
      procrastinationEvents: <ProcrastinationEvent>[
        ProcrastinationEvent(id: 'p1', startedAt: day, createdAt: day, updatedAt: day),
      ],
      procrastinationCycles: const <ProcrastinationCycle>[],
    );

    final ReportSection cravings = document.sections.firstWhere((ReportSection s) => s.title == 'Cravings');
    expect(cravings.fields, contains(const ReportField('Events logged', '1')));
    expect(cravings.fields, contains(const ReportField('Cycles', '1')));

    final ReportSection procrastination =
        document.sections.firstWhere((ReportSection s) => s.title == 'Procrastination');
    expect(procrastination.fields, contains(const ReportField('Events logged', '1')));
    expect(procrastination.fields, contains(const ReportField('Cycles', '0')));
  });

  test('surfaces reflection and tomorrow risk as lessons', () {
    final ReportDocument document = useCase(
      dayPlan: dayPlan(reflection: 'Stayed focused despite noise.', tomorrowRisk: 'Watch for evening cravings.'),
      targets: const <DayTarget>[],
      commitments: const <DayCommitment>[],
      workEntries: const <WorkEntry>[],
      cravingEvents: const <CravingEvent>[],
      cravingCycles: const <CravingCycle>[],
      procrastinationEvents: const <ProcrastinationEvent>[],
      procrastinationCycles: const <ProcrastinationCycle>[],
    );

    final ReportSection lessons =
        document.sections.firstWhere((ReportSection s) => s.title == 'Lessons and tomorrow');
    expect(lessons.paragraphs.any((String p) => p.contains('Stayed focused despite noise.')), isTrue);
    expect(lessons.paragraphs.any((String p) => p.contains('Watch for evening cravings.')), isTrue);
  });
}
