/// Unit tests for [BuildGoalReportUseCase] (plan section 18, Phase 7
/// validation).
library;

import 'package:basirah/features/craving_logs/domain/entities/craving_cycle.dart';
import 'package:basirah/features/craving_logs/domain/entities/craving_event.dart';
import 'package:basirah/features/day_planning/domain/entities/work_entry.dart';
import 'package:basirah/features/goals/domain/entities/goal.dart';
import 'package:basirah/features/procrastination_logs/domain/entities/procrastination_cycle.dart';
import 'package:basirah/features/procrastination_logs/domain/entities/procrastination_event.dart';
import 'package:basirah/features/reports/domain/entities/report_document.dart';
import 'package:basirah/features/reports/domain/usecases/build_goal_report_usecase.dart';
import 'package:basirah/features/requirements/domain/entities/requirement.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final BuildGoalReportUseCase useCase = const BuildGoalReportUseCase();
  final DateTime now = DateTime(2030, 1, 1);

  Goal goal({GoalStatus status = GoalStatus.active}) => Goal(
        id: 'g1',
        title: 'Ship the app',
        why: 'Because it matters to me.',
        fulfillmentPlan: 'Work an hour every day.',
        status: status,
        createdAt: now,
        updatedAt: now,
      );

  test('includes goal details, why, and fulfillment plan', () {
    final ReportDocument document = useCase(
      goal: goal(),
      requirements: const <Requirement>[],
      workEntries: const <WorkEntry>[],
      cravingEvents: const <CravingEvent>[],
      cravingCycles: const <CravingCycle>[],
      procrastinationEvents: const <ProcrastinationEvent>[],
      procrastinationCycles: const <ProcrastinationCycle>[],
    );

    expect(document.title, contains('Ship the app'));
    final ReportSection details = document.sections.firstWhere((ReportSection s) => s.title == 'Goal details');
    expect(details.paragraphs, contains('Why: Because it matters to me.'));
    expect(details.paragraphs, contains('Fulfillment plan: Work an hour every day.'));
  });

  test('lists each requirement as a subsection with its status', () {
    final ReportDocument document = useCase(
      goal: goal(),
      requirements: <Requirement>[
        Requirement(id: 'r1', title: 'Requirement A', status: RequirementStatus.completed, createdAt: now, updatedAt: now),
      ],
      workEntries: const <WorkEntry>[],
      cravingEvents: const <CravingEvent>[],
      cravingCycles: const <CravingCycle>[],
      procrastinationEvents: const <ProcrastinationEvent>[],
      procrastinationCycles: const <ProcrastinationCycle>[],
    );

    final ReportSection requirements =
        document.sections.firstWhere((ReportSection s) => s.title == 'Requirements');
    expect(requirements.subsections.single.title, 'Requirement A');
    expect(requirements.subsections.single.fields, contains(const ReportField('Status', 'Completed')));
  });

  test('sums worked minutes and counts distinct days worked', () {
    final ReportDocument document = useCase(
      goal: goal(),
      requirements: const <Requirement>[],
      workEntries: <WorkEntry>[
        WorkEntry(id: 'w1', dayPlanId: 'd1', startedAt: now, workedMinutes: 30, createdAt: now, updatedAt: now),
        WorkEntry(
          id: 'w2',
          dayPlanId: 'd1',
          startedAt: now.add(const Duration(days: 1)),
          workedMinutes: 30,
          createdAt: now,
          updatedAt: now,
        ),
      ],
      cravingEvents: const <CravingEvent>[],
      cravingCycles: const <CravingCycle>[],
      procrastinationEvents: const <ProcrastinationEvent>[],
      procrastinationCycles: const <ProcrastinationCycle>[],
    );

    final ReportSection time = document.sections.firstWhere((ReportSection s) => s.title == 'Time invested');
    expect(time.fields, contains(const ReportField('Total worked time', '1h')));
    expect(time.fields, contains(const ReportField('Days with work logged', '2')));
  });

  test('surfaces final result and lessons when the goal is completed', () {
    final Goal completed = goal(status: GoalStatus.completed).copyWith(
      finalResult: 'Shipped v1.0',
      lessons: 'Start smaller next time.',
    );

    final ReportDocument document = useCase(
      goal: completed,
      requirements: const <Requirement>[],
      workEntries: const <WorkEntry>[],
      cravingEvents: const <CravingEvent>[],
      cravingCycles: const <CravingCycle>[],
      procrastinationEvents: const <ProcrastinationEvent>[],
      procrastinationCycles: const <ProcrastinationCycle>[],
    );

    final ReportSection lessons =
        document.sections.firstWhere((ReportSection s) => s.title == 'Final result and lessons');
    expect(lessons.paragraphs, contains('Final result: Shipped v1.0'));
    expect(lessons.paragraphs, contains('Lessons: Start smaller next time.'));
  });
}
