/// Use case: turn a flat list of craving cycle summaries into repetition
/// statistics (plan section 7.11, "Implementation": "Repeated cycles by
/// craving/procrastination type", "Repeated cycles by optional group",
/// "Failure/grey/survival ratios inside cycles").
///
/// This is a pure function over [CravingCycleSummary] rows already
/// aggregated by `MetricsDao.getCravingCycleSummaries`, not something that
/// queries the database itself. That keeps the repetition math fully
/// unit-testable without a database, matching the style of
/// `CalculateGoalProgressUseCase` and `CalculateRequirementResistanceUseCase`.
library;

import '../../../../core/database/daos/metrics_dao.dart';

/// Repetition stats for one craving-catalog item across every cycle it
/// appeared in, used for "Your most repeated craving..." style insights.
class CatalogRepetitionStats {
  const CatalogRepetitionStats({
    required this.catalogId,
    required this.name,
    required this.cycleCount,
    required this.totalEvents,
    required this.totalFailed,
  });

  final String catalogId;
  final String name;

  /// Number of separate cycles this catalog item triggered.
  final int cycleCount;
  final int totalEvents;
  final int totalFailed;

  double get averageEventsPerCycle => cycleCount == 0 ? 0 : totalEvents / cycleCount;
  double get failureRatio => totalEvents == 0 ? 0 : totalFailed / totalEvents;
}

/// Repetition stats scoped to one optional cycle group (plan section 7.10,
/// "Group metrics").
class CycleGroupPatternStats {
  const CycleGroupPatternStats({
    required this.cycleGroupId,
    required this.name,
    required this.cycleCount,
    required this.totalEvents,
    required this.totalFailed,
  });

  final String cycleGroupId;
  final String name;
  final int cycleCount;
  final int totalEvents;
  final int totalFailed;

  double get averageEventsPerCycle => cycleCount == 0 ? 0 : totalEvents / cycleCount;
  double get failureRatio => totalEvents == 0 ? 0 : totalFailed / totalEvents;
}

class CravingCyclePatternSummary {
  const CravingCyclePatternSummary({
    required this.totalCycles,
    required this.resolvedCycles,
    required this.totalEvents,
    required this.averageEventsPerCycle,
    required this.survivalRatio,
    required this.failureRatio,
    required this.shortestSpan,
    required this.longestSpan,
    required this.mostRepeatedCatalogItems,
    required this.mostFailedCycles,
    required this.byCycleGroup,
  });

  final int totalCycles;
  final int resolvedCycles;
  final int totalEvents;
  final double averageEventsPerCycle;

  /// Survived-or-failed-or-grey ratios across every event in every cycle
  /// (not per-cycle averages), so cycles with more events weigh more.
  final double survivalRatio;
  final double failureRatio;

  /// Shortest/longest wall-clock span from first to last event among
  /// cycles that have at least two events. Null if no cycle qualifies.
  final Duration? shortestSpan;
  final Duration? longestSpan;

  /// Catalog items ranked by how many separate cycles they triggered,
  /// descending, capped to a short list for display.
  final List<CatalogRepetitionStats> mostRepeatedCatalogItems;

  /// Cycles with the worst failure ratio among cycles that have at least
  /// one event, descending, capped to a short list for display.
  final List<CravingCycleSummary> mostFailedCycles;

  /// Per cycle-group breakdown, descending by cycle count. Empty if no
  /// cycle in the input was assigned to a group.
  final List<CycleGroupPatternStats> byCycleGroup;

  static const CravingCyclePatternSummary empty = CravingCyclePatternSummary(
    totalCycles: 0,
    resolvedCycles: 0,
    totalEvents: 0,
    averageEventsPerCycle: 0,
    survivalRatio: 0,
    failureRatio: 0,
    shortestSpan: null,
    longestSpan: null,
    mostRepeatedCatalogItems: <CatalogRepetitionStats>[],
    mostFailedCycles: <CravingCycleSummary>[],
    byCycleGroup: <CycleGroupPatternStats>[],
  );
}

class AnalyzeCravingCyclePatternsUseCase {
  const AnalyzeCravingCyclePatternsUseCase();

  CravingCyclePatternSummary call(
    List<CravingCycleSummary> cycles, {
    Map<String, String> catalogNames = const <String, String>{},
    Map<String, String> cycleGroupNames = const <String, String>{},
    int topCatalogLimit = 5,
    int topFailedCyclesLimit = 5,
  }) {
    if (cycles.isEmpty) {
      return CravingCyclePatternSummary.empty;
    }

    int totalEvents = 0;
    int totalSurvived = 0;
    int totalFailed = 0;
    int resolvedCycles = 0;
    final List<Duration> spans = <Duration>[];
    final Map<String, _Agg> catalogAgg = <String, _Agg>{};
    final Map<String, _Agg> groupAgg = <String, _Agg>{};

    for (final CravingCycleSummary cycle in cycles) {
      totalEvents += cycle.eventCount;
      totalSurvived += cycle.survivedCount;
      totalFailed += cycle.failedCount;
      if (cycle.status != 'active') {
        resolvedCycles++;
      }
      final Duration? span = cycle.span;
      if (span != null) {
        spans.add(span);
      }
      if (cycle.catalogId != null) {
        catalogAgg.putIfAbsent(cycle.catalogId!, _Agg.new).add(cycle);
      }
      if (cycle.cycleGroupId != null) {
        groupAgg.putIfAbsent(cycle.cycleGroupId!, _Agg.new).add(cycle);
      }
    }

    spans.sort();

    final List<CatalogRepetitionStats> catalogStats = catalogAgg.entries
        .map((MapEntry<String, _Agg> entry) => CatalogRepetitionStats(
              catalogId: entry.key,
              name: catalogNames[entry.key] ?? entry.key,
              cycleCount: entry.value.cycleCount,
              totalEvents: entry.value.totalEvents,
              totalFailed: entry.value.totalFailed,
            ))
        .toList()
      ..sort((CatalogRepetitionStats a, CatalogRepetitionStats b) => b.cycleCount.compareTo(a.cycleCount));

    final List<CycleGroupPatternStats> groupStats = groupAgg.entries
        .map((MapEntry<String, _Agg> entry) => CycleGroupPatternStats(
              cycleGroupId: entry.key,
              name: cycleGroupNames[entry.key] ?? entry.key,
              cycleCount: entry.value.cycleCount,
              totalEvents: entry.value.totalEvents,
              totalFailed: entry.value.totalFailed,
            ))
        .toList()
      ..sort((CycleGroupPatternStats a, CycleGroupPatternStats b) => b.cycleCount.compareTo(a.cycleCount));

    final List<CravingCycleSummary> failureRanked = cycles.where((CravingCycleSummary c) => c.eventCount > 0).toList()
      ..sort((CravingCycleSummary a, CravingCycleSummary b) =>
          (b.failedCount / b.eventCount).compareTo(a.failedCount / a.eventCount));

    return CravingCyclePatternSummary(
      totalCycles: cycles.length,
      resolvedCycles: resolvedCycles,
      totalEvents: totalEvents,
      averageEventsPerCycle: totalEvents / cycles.length,
      survivalRatio: totalEvents == 0 ? 0 : totalSurvived / totalEvents,
      failureRatio: totalEvents == 0 ? 0 : totalFailed / totalEvents,
      shortestSpan: spans.isEmpty ? null : spans.first,
      longestSpan: spans.isEmpty ? null : spans.last,
      mostRepeatedCatalogItems: catalogStats.take(topCatalogLimit).toList(growable: false),
      mostFailedCycles: failureRanked.take(topFailedCyclesLimit).toList(growable: false),
      byCycleGroup: groupStats,
    );
  }
}

class _Agg {
  int cycleCount = 0;
  int totalEvents = 0;
  int totalFailed = 0;

  void add(CravingCycleSummary cycle) {
    cycleCount++;
    totalEvents += cycle.eventCount;
    totalFailed += cycle.failedCount;
  }
}
