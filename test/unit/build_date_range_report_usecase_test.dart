/// Unit tests for [BuildDateRangeReportUseCase] (plan section 18, Phase 7
/// validation).
library;

import 'package:basirah/core/database/daos/metrics_dao.dart';
import 'package:basirah/features/craving_logs/domain/entities/craving_event.dart';
import 'package:basirah/features/day_planning/domain/entities/day_commitment.dart';
import 'package:basirah/features/day_planning/domain/entities/day_plan.dart';
import 'package:basirah/features/day_planning/domain/entities/day_target.dart';
import 'package:basirah/features/metrics/domain/usecases/analyze_craving_cycle_patterns_usecase.dart';
import 'package:basirah/features/metrics/domain/usecases/analyze_procrastination_cycle_patterns_usecase.dart';
import 'package:basirah/features/procrastination_logs/domain/entities/procrastination_event.dart';
import 'package:basirah/features/reports/domain/entities/report_document.dart';
import 'package:basirah/features/reports/domain/usecases/build_date_range_report_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final BuildDateRangeReportUseCase useCase = const BuildDateRangeReportUseCase();
  final DateTime start = DateTime(2030, 1, 1);
  final DateTime end = DateTime(2030, 1, 8);

  ReportDocument buildWith({
    List<DayPlan> dayPlans = const <DayPlan>[],
    List<DayTarget> dayTargets = const <DayTarget>[],
    List<DayCommitment> dayCommitments = const <DayCommitment>[],
    List<CravingEvent> cravingEvents = const <CravingEvent>[],
    List<ProcrastinationEvent> procrastinationEvents = const <ProcrastinationEvent>[],
  }) {
    return useCase(
      title: 'Weekly Report',
      start: start,
      endExclusive: end,
      dayPlans: dayPlans,
      dayTargets: dayTargets,
      dayCommitments: dayCommitments,
      cravingEvents: cravingEvents,
      procrastinationEvents: procrastinationEvents,
      cravingCyclePatterns: CravingCyclePatternSummary.empty,
      procrastinationCyclePatterns: ProcrastinationCyclePatternSummary.empty,
      mostCommonCravingCatalog: const <CatalogFrequency>[],
      mostCommonProcrastinationCatalog: const <CatalogFrequency>[],
    );
  }

  test('sums planned/actual minutes and counts distinct goals/requirements', () {
    final DateTime now = DateTime(2030, 1, 3);
    final ReportDocument document = buildWith(
      dayTargets: <DayTarget>[
        DayTarget(
          id: 't1',
          dayPlanId: 'd1',
          goalId: 'g1',
          plannedMinutes: 60,
          actualMinutes: 30,
          createdAt: now,
          updatedAt: now,
        ),
        DayTarget(
          id: 't2',
          dayPlanId: 'd1',
          requirementId: 'r1',
          plannedMinutes: 30,
          actualMinutes: 30,
          createdAt: now,
          updatedAt: now,
        ),
      ],
    );

    final ReportSection summary = document.sections.firstWhere((ReportSection s) => s.title == 'Summary');
    expect(summary.fields, contains(const ReportField('Total planned time', '1h 30m')));
    expect(summary.fields, contains(const ReportField('Total worked time', '1h')));
    expect(summary.fields, contains(const ReportField('Goals worked on', '1')));
    expect(summary.fields, contains(const ReportField('Requirements worked on', '1')));
  });

  test('counts done commitments out of total', () {
    final DateTime now = DateTime(2030, 1, 3);
    final ReportDocument document = buildWith(
      dayCommitments: <DayCommitment>[
        DayCommitment(
          id: 'c1',
          dayPlanId: 'd1',
          title: 'A',
          status: CommitmentStatus.done,
          createdAt: now,
          updatedAt: now,
        ),
        DayCommitment(
          id: 'c2',
          dayPlanId: 'd1',
          title: 'B',
          status: CommitmentStatus.missed,
          createdAt: now,
          updatedAt: now,
        ),
      ],
    );

    final ReportSection summary = document.sections.firstWhere((ReportSection s) => s.title == 'Summary');
    expect(summary.fields, contains(const ReportField('Daily commitments completed', '1 of 2')));
  });

  test('ranks repeated triggers by frequency', () {
    final DateTime now = DateTime(2030, 1, 3);
    final ReportDocument document = buildWith(
      cravingEvents: <CravingEvent>[
        CravingEvent(id: 'e1', occurredAt: now, trigger: 'Boredom', createdAt: now, updatedAt: now),
        CravingEvent(id: 'e2', occurredAt: now, trigger: 'Boredom', createdAt: now, updatedAt: now),
        CravingEvent(id: 'e3', occurredAt: now, trigger: 'Stress', createdAt: now, updatedAt: now),
      ],
    );

    final ReportSection triggers =
        document.sections.firstWhere((ReportSection s) => s.title == 'Repeated triggers');
    expect(triggers.bullets.first, contains('Boredom (2x)'));
  });

  test('collects recovery strategies from both cravings and procrastination', () {
    final DateTime now = DateTime(2030, 1, 3);
    final ReportDocument document = buildWith(
      cravingEvents: <CravingEvent>[
        CravingEvent(id: 'e1', occurredAt: now, whatHelped: 'Took a walk', createdAt: now, updatedAt: now),
      ],
      procrastinationEvents: <ProcrastinationEvent>[
        ProcrastinationEvent(id: 'p1', startedAt: now, whatFixedIt: 'Broke task into steps', createdAt: now, updatedAt: now),
      ],
    );

    final ReportSection recovery =
        document.sections.firstWhere((ReportSection s) => s.title == 'Best recovery strategies');
    expect(recovery.bullets, containsAll(<String>['Took a walk', 'Broke task into steps']));
  });

  test('collects day plan reflections as major lessons', () {
    final DateTime now = DateTime(2030, 1, 3);
    final ReportDocument document = buildWith(
      dayPlans: <DayPlan>[
        DayPlan(id: 'd1', localDate: now, reflection: 'Mornings work best.', createdAt: now, updatedAt: now),
      ],
    );

    final ReportSection lessons = document.sections.firstWhere((ReportSection s) => s.title == 'Major lessons');
    expect(lessons.bullets, contains('Mornings work best.'));
  });
}
