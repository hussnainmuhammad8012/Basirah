/// Unit tests for [AnalyzeProcrastinationCyclePatternsUseCase] (plan
/// section 18, "Unit tests for scoring functions" and Phase 6 validation).
library;

import 'package:basirah/core/database/daos/metrics_dao.dart';
import 'package:basirah/features/metrics/domain/usecases/analyze_procrastination_cycle_patterns_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

ProcrastinationCycleSummary _cycle({
  required String cycleId,
  String? catalogId,
  String? cycleGroupId,
  String status = 'active',
  int eventCount = 0,
  int totalMinutes = 0,
  int? longestEventMinutes,
}) {
  return ProcrastinationCycleSummary(
    cycleId: cycleId,
    catalogId: catalogId,
    cycleGroupId: cycleGroupId,
    goalId: null,
    requirementId: null,
    status: status,
    startedAt: DateTime(2030, 1, 1),
    eventCount: eventCount,
    totalMinutes: totalMinutes,
    longestEventMinutes: longestEventMinutes,
  );
}

void main() {
  final AnalyzeProcrastinationCyclePatternsUseCase useCase =
      const AnalyzeProcrastinationCyclePatternsUseCase();

  test('returns the empty summary for no cycles', () {
    final ProcrastinationCyclePatternSummary summary = useCase(const <ProcrastinationCycleSummary>[]);
    expect(summary.totalCycles, 0);
    expect(summary.mostRepeatedCatalogItems, isEmpty);
    expect(summary.longestSingleEventMinutes, isNull);
  });

  test('aggregates totals and averages across all cycles', () {
    final List<ProcrastinationCycleSummary> cycles = <ProcrastinationCycleSummary>[
      _cycle(cycleId: 'c1', eventCount: 3, totalMinutes: 90, longestEventMinutes: 40),
      _cycle(cycleId: 'c2', eventCount: 1, totalMinutes: 10, longestEventMinutes: 10),
    ];

    final ProcrastinationCyclePatternSummary summary = useCase(cycles);
    expect(summary.totalCycles, 2);
    expect(summary.totalEvents, 4);
    expect(summary.totalMinutes, 100);
    expect(summary.averageEventsPerCycle, 2);
    expect(summary.averageMinutesPerCycle, 50);
    expect(summary.longestSingleEventMinutes, 40);
  });

  test('counts non-active cycles as resolved', () {
    final List<ProcrastinationCycleSummary> cycles = <ProcrastinationCycleSummary>[
      _cycle(cycleId: 'c1', status: 'resolved'),
      _cycle(cycleId: 'c2', status: 'active'),
    ];

    final ProcrastinationCyclePatternSummary summary = useCase(cycles);
    expect(summary.resolvedCycles, 1);
  });

  test('ranks catalog items by how many cycles they triggered', () {
    final List<ProcrastinationCycleSummary> cycles = <ProcrastinationCycleSummary>[
      _cycle(cycleId: 'c1', catalogId: 'social-media', eventCount: 2, totalMinutes: 30),
      _cycle(cycleId: 'c2', catalogId: 'social-media', eventCount: 1, totalMinutes: 10),
      _cycle(cycleId: 'c3', catalogId: 'cleaning', eventCount: 1, totalMinutes: 5),
    ];

    final ProcrastinationCyclePatternSummary summary = useCase(
      cycles,
      catalogNames: const <String, String>{'social-media': 'Social media', 'cleaning': 'Cleaning'},
    );

    expect(summary.mostRepeatedCatalogItems, hasLength(2));
    final ProcrastinationCatalogRepetitionStats top = summary.mostRepeatedCatalogItems.first;
    expect(top.catalogId, 'social-media');
    expect(top.name, 'Social media');
    expect(top.cycleCount, 2);
    expect(top.totalMinutes, 40);
    expect(top.averageMinutesPerCycle, 20);
  });

  test('ranks cycles by total minutes spent, descending', () {
    final List<ProcrastinationCycleSummary> cycles = <ProcrastinationCycleSummary>[
      _cycle(cycleId: 'short', totalMinutes: 15),
      _cycle(cycleId: 'long', totalMinutes: 120),
      _cycle(cycleId: 'medium', totalMinutes: 45),
    ];

    final ProcrastinationCyclePatternSummary summary = useCase(cycles);
    expect(summary.mostTimeConsumingCycles.map((ProcrastinationCycleSummary c) => c.cycleId), <String>[
      'long',
      'medium',
      'short',
    ]);
  });

  test('groups repetition stats by optional cycle group', () {
    final List<ProcrastinationCycleSummary> cycles = <ProcrastinationCycleSummary>[
      _cycle(cycleId: 'c1', cycleGroupId: 'g1', eventCount: 2, totalMinutes: 20),
      _cycle(cycleId: 'c2', cycleGroupId: 'g1', eventCount: 1, totalMinutes: 10),
      _cycle(cycleId: 'c3', cycleGroupId: null, eventCount: 5, totalMinutes: 200),
    ];

    final ProcrastinationCyclePatternSummary summary = useCase(
      cycles,
      cycleGroupNames: const <String, String>{'g1': 'Avoiding writing'},
    );

    expect(summary.byCycleGroup, hasLength(1));
    expect(summary.byCycleGroup.single.cycleGroupId, 'g1');
    expect(summary.byCycleGroup.single.name, 'Avoiding writing');
    expect(summary.byCycleGroup.single.cycleCount, 2);
    expect(summary.byCycleGroup.single.totalMinutes, 30);
  });

  test('respects the topCatalogLimit and topTimeConsumingCyclesLimit parameters', () {
    final List<ProcrastinationCycleSummary> cycles = List<ProcrastinationCycleSummary>.generate(
      10,
      (int i) => _cycle(cycleId: 'c$i', catalogId: 'cat$i', eventCount: 1, totalMinutes: i.toDouble().toInt()),
    );

    final ProcrastinationCyclePatternSummary summary =
        useCase(cycles, topCatalogLimit: 2, topTimeConsumingCyclesLimit: 3);
    expect(summary.mostRepeatedCatalogItems, hasLength(2));
    expect(summary.mostTimeConsumingCycles, hasLength(3));
  });
}
