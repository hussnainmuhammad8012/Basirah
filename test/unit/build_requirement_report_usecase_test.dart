/// Unit tests for [BuildRequirementReportUseCase] (plan section 18,
/// Phase 7 validation).
library;

import 'package:basirah/features/craving_logs/domain/entities/craving_cycle.dart';
import 'package:basirah/features/craving_logs/domain/entities/craving_event.dart';
import 'package:basirah/features/day_planning/domain/entities/work_entry.dart';
import 'package:basirah/features/procrastination_logs/domain/entities/procrastination_cycle.dart';
import 'package:basirah/features/procrastination_logs/domain/entities/procrastination_event.dart';
import 'package:basirah/features/reports/domain/entities/report_document.dart';
import 'package:basirah/features/reports/domain/usecases/build_requirement_report_usecase.dart';
import 'package:basirah/features/requirements/domain/entities/requirement.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final BuildRequirementReportUseCase useCase = const BuildRequirementReportUseCase();
  final DateTime now = DateTime(2030, 1, 1);

  Requirement requirement({String? parentRequirementId}) => Requirement(
        id: 'r1',
        title: 'Write chapter 1',
        parentRequirementId: parentRequirementId,
        status: RequirementStatus.active,
        createdAt: now,
        updatedAt: now,
      );

  test('shows "none (top-level)" when there is no parent', () {
    final ReportDocument document = useCase(
      requirement: requirement(),
      children: const <Requirement>[],
      workEntries: const <WorkEntry>[],
      cravingEvents: const <CravingEvent>[],
      cravingCycles: const <CravingCycle>[],
      procrastinationEvents: const <ProcrastinationEvent>[],
      procrastinationCycles: const <ProcrastinationCycle>[],
    );

    final ReportSection details =
        document.sections.firstWhere((ReportSection s) => s.title == 'Requirement details');
    expect(details.fields, contains(const ReportField('Parent requirement', 'none (top-level)')));
  });

  test('shows the parent title when one is provided', () {
    final Requirement parent =
        Requirement(id: 'p1', title: 'Book outline', status: RequirementStatus.active, createdAt: now, updatedAt: now);

    final ReportDocument document = useCase(
      requirement: requirement(parentRequirementId: 'p1'),
      parent: parent,
      children: const <Requirement>[],
      workEntries: const <WorkEntry>[],
      cravingEvents: const <CravingEvent>[],
      cravingCycles: const <CravingCycle>[],
      procrastinationEvents: const <ProcrastinationEvent>[],
      procrastinationCycles: const <ProcrastinationCycle>[],
    );

    final ReportSection details =
        document.sections.firstWhere((ReportSection s) => s.title == 'Requirement details');
    expect(details.fields, contains(const ReportField('Parent requirement', 'Book outline')));
  });

  test('lists cravings and procrastination attached to the requirement', () {
    final ReportDocument document = useCase(
      requirement: requirement(),
      children: const <Requirement>[],
      workEntries: const <WorkEntry>[],
      cravingEvents: <CravingEvent>[
        CravingEvent(id: 'e1', occurredAt: now, freeTextName: 'Sugar', createdAt: now, updatedAt: now),
      ],
      cravingCycles: const <CravingCycle>[],
      procrastinationEvents: <ProcrastinationEvent>[
        ProcrastinationEvent(id: 'p1', startedAt: now, durationMinutes: 20, createdAt: now, updatedAt: now),
      ],
      procrastinationCycles: const <ProcrastinationCycle>[],
    );

    final ReportSection cravings =
        document.sections.firstWhere((ReportSection s) => s.title == 'Detailed Cravings Log');
    expect(cravings.subsections.single.title, contains('Sugar'));

    final ReportSection procrastination =
        document.sections.firstWhere((ReportSection s) => s.title == 'Detailed Procrastination Log');
    final ReportField durationField = procrastination.subsections.single.fields
        .firstWhere((ReportField f) => f.label == 'Duration');
    expect(durationField.value, contains('20'));
  });
}
