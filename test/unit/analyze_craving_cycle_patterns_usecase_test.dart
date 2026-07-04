/// Unit tests for [AnalyzeCravingCyclePatternsUseCase] (plan section 18,
/// "Unit tests for scoring functions" and Phase 6 validation).
library;

import 'package:basirah/core/database/daos/metrics_dao.dart';
import 'package:basirah/features/metrics/domain/usecases/analyze_craving_cycle_patterns_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

CravingCycleSummary _cycle({
  required String cycleId,
  String? catalogId,
  String? cycleGroupId,
  String status = 'active',
  int eventCount = 0,
  int survivedCount = 0,
  int failedCount = 0,
  int greyCount = 0,
  DateTime? firstEventAt,
  DateTime? lastEventAt,
}) {
  return CravingCycleSummary(
    cycleId: cycleId,
    catalogId: catalogId,
    cycleGroupId: cycleGroupId,
    goalId: null,
    requirementId: null,
    status: status,
    startedAt: DateTime(2030, 1, 1),
    eventCount: eventCount,
    survivedCount: survivedCount,
    failedCount: failedCount,
    greyCount: greyCount,
    averageIntensity: null,
    firstEventAt: firstEventAt,
    lastEventAt: lastEventAt,
  );
}

void main() {
  final AnalyzeCravingCyclePatternsUseCase useCase = const AnalyzeCravingCyclePatternsUseCase();

  test('returns the empty summary for no cycles', () {
    final CravingCyclePatternSummary summary = useCase(const <CravingCycleSummary>[]);
    expect(summary.totalCycles, 0);
    expect(summary.mostRepeatedCatalogItems, isEmpty);
  });

  test('aggregates totals and ratios across all cycles', () {
    final List<CravingCycleSummary> cycles = <CravingCycleSummary>[
      _cycle(cycleId: 'c1', catalogId: 'sugar', eventCount: 4, survivedCount: 3, failedCount: 1),
      _cycle(cycleId: 'c2', catalogId: 'sugar', eventCount: 2, survivedCount: 0, failedCount: 2),
    ];

    final CravingCyclePatternSummary summary = useCase(cycles);
    expect(summary.totalCycles, 2);
    expect(summary.totalEvents, 6);
    expect(summary.averageEventsPerCycle, 3);
    expect(summary.survivalRatio, closeTo(0.5, 0.0001));
    expect(summary.failureRatio, closeTo(0.5, 0.0001));
  });

  test('counts non-active cycles as resolved', () {
    final List<CravingCycleSummary> cycles = <CravingCycleSummary>[
      _cycle(cycleId: 'c1', status: 'resolved'),
      _cycle(cycleId: 'c2', status: 'active'),
      _cycle(cycleId: 'c3', status: 'abandoned'),
    ];

    final CravingCyclePatternSummary summary = useCase(cycles);
    expect(summary.resolvedCycles, 2);
  });

  test('computes shortest and longest spans among cycles with events', () {
    final DateTime start = DateTime(2030, 1, 1);
    final List<CravingCycleSummary> cycles = <CravingCycleSummary>[
      _cycle(
        cycleId: 'c1',
        eventCount: 2,
        firstEventAt: start,
        lastEventAt: start.add(const Duration(minutes: 10)),
      ),
      _cycle(
        cycleId: 'c2',
        eventCount: 2,
        firstEventAt: start,
        lastEventAt: start.add(const Duration(hours: 2)),
      ),
      _cycle(cycleId: 'c3', eventCount: 0), // no span
    ];

    final CravingCyclePatternSummary summary = useCase(cycles);
    expect(summary.shortestSpan, const Duration(minutes: 10));
    expect(summary.longestSpan, const Duration(hours: 2));
  });

  test('ranks catalog items by how many cycles they triggered', () {
    final List<CravingCycleSummary> cycles = <CravingCycleSummary>[
      _cycle(cycleId: 'c1', catalogId: 'sugar', eventCount: 2, failedCount: 1),
      _cycle(cycleId: 'c2', catalogId: 'sugar', eventCount: 3, failedCount: 1),
      _cycle(cycleId: 'c3', catalogId: 'social-media', eventCount: 1, failedCount: 0),
    ];

    final CravingCyclePatternSummary summary = useCase(
      cycles,
      catalogNames: const <String, String>{'sugar': 'Sugar', 'social-media': 'Social media'},
    );

    expect(summary.mostRepeatedCatalogItems, hasLength(2));
    final CatalogRepetitionStats top = summary.mostRepeatedCatalogItems.first;
    expect(top.catalogId, 'sugar');
    expect(top.name, 'Sugar');
    expect(top.cycleCount, 2);
    expect(top.totalEvents, 5);
    expect(top.averageEventsPerCycle, 2.5);
    expect(top.failureRatio, closeTo(0.4, 0.0001));
  });

  test('ranks cycles by failure ratio, ignoring cycles with no events', () {
    final List<CravingCycleSummary> cycles = <CravingCycleSummary>[
      _cycle(cycleId: 'low-failure', eventCount: 4, failedCount: 1),
      _cycle(cycleId: 'high-failure', eventCount: 4, failedCount: 3),
      _cycle(cycleId: 'no-events', eventCount: 0),
    ];

    final CravingCyclePatternSummary summary = useCase(cycles);
    expect(summary.mostFailedCycles.map((CravingCycleSummary c) => c.cycleId), <String>[
      'high-failure',
      'low-failure',
    ]);
  });

  test('groups repetition stats by optional cycle group', () {
    final List<CravingCycleSummary> cycles = <CravingCycleSummary>[
      _cycle(cycleId: 'c1', cycleGroupId: 'g1', eventCount: 2, failedCount: 1),
      _cycle(cycleId: 'c2', cycleGroupId: 'g1', eventCount: 1, failedCount: 0),
      _cycle(cycleId: 'c3', cycleGroupId: null, eventCount: 5, failedCount: 5),
    ];

    final CravingCyclePatternSummary summary = useCase(
      cycles,
      cycleGroupNames: const <String, String>{'g1': 'Late-night snacking'},
    );

    expect(summary.byCycleGroup, hasLength(1));
    expect(summary.byCycleGroup.single.cycleGroupId, 'g1');
    expect(summary.byCycleGroup.single.name, 'Late-night snacking');
    expect(summary.byCycleGroup.single.cycleCount, 2);
    expect(summary.byCycleGroup.single.totalEvents, 3);
  });

  test('respects the topCatalogLimit and topFailedCyclesLimit parameters', () {
    final List<CravingCycleSummary> cycles = List<CravingCycleSummary>.generate(
      10,
      (int i) => _cycle(cycleId: 'c$i', catalogId: 'cat$i', eventCount: 1, failedCount: 1),
    );

    final CravingCyclePatternSummary summary = useCase(cycles, topCatalogLimit: 2, topFailedCyclesLimit: 3);
    expect(summary.mostRepeatedCatalogItems, hasLength(2));
    expect(summary.mostFailedCycles, hasLength(3));
  });
}
