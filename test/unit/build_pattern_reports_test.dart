/// Unit tests for the pattern-based report builders (plan section 18,
/// Phase 7 validation): [BuildCravingPatternReportUseCase],
/// [BuildProcrastinationPatternReportUseCase],
/// [BuildCycleRepetitionReportUseCase], [BuildCycleGroupReportUseCase].
/// Grouped in one file since each is a thin formatting layer over
/// already-tested Phase 6 aggregates.
library;

import 'package:basirah/core/database/daos/metrics_dao.dart';
import 'package:basirah/core/domain/urge_enums.dart';
import 'package:basirah/features/cycle_groups/domain/entities/cycle_group.dart';
import 'package:basirah/features/metrics/domain/usecases/analyze_craving_cycle_patterns_usecase.dart';
import 'package:basirah/features/metrics/domain/usecases/analyze_procrastination_cycle_patterns_usecase.dart';
import 'package:basirah/features/reports/domain/entities/report_document.dart';
import 'package:basirah/features/reports/domain/usecases/build_craving_pattern_report_usecase.dart';
import 'package:basirah/features/reports/domain/usecases/build_cycle_group_report_usecase.dart';
import 'package:basirah/features/reports/domain/usecases/build_cycle_repetition_report_usecase.dart';
import 'package:basirah/features/reports/domain/usecases/build_procrastination_pattern_report_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime start = DateTime(2030, 1, 1);
  final DateTime end = DateTime(2030, 1, 8);

  group('BuildCravingPatternReportUseCase', () {
    test('reports survival ratio and most common/failed catalog items', () {
      final ReportDocument document = const BuildCravingPatternReportUseCase()(
        start: start,
        endExclusive: end,
        outcomeCounts: const CravingOutcomeCounts(total: 10, survived: 7, failed: 2, grey: 1),
        mostCommon: const <CatalogFrequency>[CatalogFrequency(catalogId: 'c1', name: 'Sugar', count: 5)],
        mostFailed: const <CatalogFrequency>[CatalogFrequency(catalogId: 'c1', name: 'Sugar', count: 2)],
        timeOfDayDistribution: const <HourBucketCount>[HourBucketCount(hour: 20, count: 4)],
      );

      final ReportSection overview = document.sections.firstWhere((ReportSection s) => s.title == 'Overview');
      expect(overview.fields, contains(const ReportField('Survival ratio', '70%')));

      final ReportSection timeOfDay = document.sections.firstWhere((ReportSection s) => s.title == 'Time of day');
      expect(timeOfDay.bullets.single, contains('20:00'));
    });
  });

  group('BuildProcrastinationPatternReportUseCase', () {
    test('reports totals and highest time by requirement', () {
      final ReportDocument document = const BuildProcrastinationPatternReportUseCase()(
        start: start,
        endExclusive: end,
        stats: const ProcrastinationStats(eventCount: 4, totalMinutes: 120),
        mostCommon: const <CatalogFrequency>[CatalogFrequency(catalogId: 'p1', name: 'Social media', count: 3)],
        minutesByRequirement: const <RequirementMinutesRow>[
          RequirementMinutesRow(requirementId: 'r1', title: 'Thesis', minutes: 90, eventCount: 3),
        ],
      );

      final ReportSection overview = document.sections.firstWhere((ReportSection s) => s.title == 'Overview');
      expect(overview.fields, contains(const ReportField('Total time', '2h')));

      final ReportSection byRequirement =
          document.sections.firstWhere((ReportSection s) => s.title == 'Highest time by requirement');
      expect(byRequirement.bullets.single, contains('Thesis'));
      expect(byRequirement.bullets.single, contains('1h 30m'));
    });
  });

  group('BuildCycleRepetitionReportUseCase', () {
    test('reports craving and procrastination cycle stats side by side', () {
      final ReportDocument document = const BuildCycleRepetitionReportUseCase()(
        start: start,
        endExclusive: end,
        craving: CravingCyclePatternSummary.empty,
        procrastination: ProcrastinationCyclePatternSummary.empty,
      );

      expect(document.sections.map((ReportSection s) => s.title),
          containsAll(<String>['Craving cycles', 'Procrastination cycles']));
    });
  });

  group('BuildCycleGroupReportUseCase', () {
    test('reports the group name, type, and cycle totals', () {
      final DateTime now = DateTime(2030, 1, 1);
      final CycleGroup group = CycleGroup(
        id: 'g1',
        name: 'Evening dopamine loop',
        groupType: CycleGroupType.craving,
        createdAt: now,
        updatedAt: now,
      );

      final ReportDocument document = const BuildCycleGroupReportUseCase()(
        group: group,
        craving: CravingCyclePatternSummary.empty,
        procrastination: ProcrastinationCyclePatternSummary.empty,
      );

      expect(document.title, contains('Evening dopamine loop'));
      final ReportSection details = document.sections.firstWhere((ReportSection s) => s.title == 'Group details');
      expect(details.fields, contains(const ReportField('Type', 'Craving')));
    });
  });
}
