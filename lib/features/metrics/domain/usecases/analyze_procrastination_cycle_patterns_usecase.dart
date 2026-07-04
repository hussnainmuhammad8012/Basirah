/// Use case: turn a flat list of procrastination cycle summaries into
/// repetition statistics (plan section 7.11, "Implementation": "Repeated
/// cycles by craving/procrastination type", "Repeated cycles by optional
/// group").
///
/// Mirrors [AnalyzeCravingCyclePatternsUseCase], but ranks by time spent
/// rather than failure ratio since procrastination cycles do not have a
/// survived/failed/grey outcome (plan section 7.9).
library;

import '../../../../core/database/daos/metrics_dao.dart';

/// Repetition stats for one procrastination-catalog item across every
/// cycle it appeared in, used for "Requirement X has the highest
/// procrastination time" style insights.
class ProcrastinationCatalogRepetitionStats {
  const ProcrastinationCatalogRepetitionStats({
    required this.catalogId,
    required this.name,
    required this.cycleCount,
    required this.totalEvents,
    required this.totalMinutes,
  });

  final String catalogId;
  final String name;

  /// Number of separate cycles this catalog item triggered.
  final int cycleCount;
  final int totalEvents;
  final int totalMinutes;

  double get averageEventsPerCycle => cycleCount == 0 ? 0 : totalEvents / cycleCount;
  double get averageMinutesPerCycle => cycleCount == 0 ? 0 : totalMinutes / cycleCount;
}

/// Repetition stats scoped to one optional cycle group (plan section 7.10,
/// "Group metrics").
class ProcrastinationCycleGroupPatternStats {
  const ProcrastinationCycleGroupPatternStats({
    required this.cycleGroupId,
    required this.name,
    required this.cycleCount,
    required this.totalEvents,
    required this.totalMinutes,
  });

  final String cycleGroupId;
  final String name;
  final int cycleCount;
  final int totalEvents;
  final int totalMinutes;

  double get averageEventsPerCycle => cycleCount == 0 ? 0 : totalEvents / cycleCount;
  double get averageMinutesPerCycle => cycleCount == 0 ? 0 : totalMinutes / cycleCount;
}

class ProcrastinationCyclePatternSummary {
  const ProcrastinationCyclePatternSummary({
    required this.totalCycles,
    required this.resolvedCycles,
    required this.totalEvents,
    required this.totalMinutes,
    required this.averageEventsPerCycle,
    required this.averageMinutesPerCycle,
    required this.longestSingleEventMinutes,
    required this.mostRepeatedCatalogItems,
    required this.mostTimeConsumingCycles,
    required this.byCycleGroup,
  });

  final int totalCycles;
  final int resolvedCycles;
  final int totalEvents;
  final int totalMinutes;
  final double averageEventsPerCycle;
  final double averageMinutesPerCycle;
  final int? longestSingleEventMinutes;

  /// Catalog items ranked by how many separate cycles they triggered,
  /// descending, capped to a short list for display.
  final List<ProcrastinationCatalogRepetitionStats> mostRepeatedCatalogItems;

  /// Cycles ranked by total minutes spent, descending, capped to a short
  /// list for display ("This procrastination cycle returned 3 times...").
  final List<ProcrastinationCycleSummary> mostTimeConsumingCycles;

  /// Per cycle-group breakdown, descending by cycle count. Empty if no
  /// cycle in the input was assigned to a group.
  final List<ProcrastinationCycleGroupPatternStats> byCycleGroup;

  static const ProcrastinationCyclePatternSummary empty = ProcrastinationCyclePatternSummary(
    totalCycles: 0,
    resolvedCycles: 0,
    totalEvents: 0,
    totalMinutes: 0,
    averageEventsPerCycle: 0,
    averageMinutesPerCycle: 0,
    longestSingleEventMinutes: null,
    mostRepeatedCatalogItems: <ProcrastinationCatalogRepetitionStats>[],
    mostTimeConsumingCycles: <ProcrastinationCycleSummary>[],
    byCycleGroup: <ProcrastinationCycleGroupPatternStats>[],
  );
}

class AnalyzeProcrastinationCyclePatternsUseCase {
  const AnalyzeProcrastinationCyclePatternsUseCase();

  ProcrastinationCyclePatternSummary call(
    List<ProcrastinationCycleSummary> cycles, {
    Map<String, String> catalogNames = const <String, String>{},
    Map<String, String> cycleGroupNames = const <String, String>{},
    int topCatalogLimit = 5,
    int topTimeConsumingCyclesLimit = 5,
  }) {
    if (cycles.isEmpty) {
      return ProcrastinationCyclePatternSummary.empty;
    }

    int totalEvents = 0;
    int totalMinutes = 0;
    int resolvedCycles = 0;
    int? longestSingleEventMinutes;
    final Map<String, _Agg> catalogAgg = <String, _Agg>{};
    final Map<String, _Agg> groupAgg = <String, _Agg>{};

    for (final ProcrastinationCycleSummary cycle in cycles) {
      totalEvents += cycle.eventCount;
      totalMinutes += cycle.totalMinutes;
      if (cycle.status != 'active') {
        resolvedCycles++;
      }
      final int? longest = cycle.longestEventMinutes;
      if (longest != null && (longestSingleEventMinutes == null || longest > longestSingleEventMinutes)) {
        longestSingleEventMinutes = longest;
      }
      if (cycle.catalogId != null) {
        catalogAgg.putIfAbsent(cycle.catalogId!, _Agg.new).add(cycle);
      }
      if (cycle.cycleGroupId != null) {
        groupAgg.putIfAbsent(cycle.cycleGroupId!, _Agg.new).add(cycle);
      }
    }

    final List<ProcrastinationCatalogRepetitionStats> catalogStats = catalogAgg.entries
        .map((MapEntry<String, _Agg> entry) => ProcrastinationCatalogRepetitionStats(
              catalogId: entry.key,
              name: catalogNames[entry.key] ?? entry.key,
              cycleCount: entry.value.cycleCount,
              totalEvents: entry.value.totalEvents,
              totalMinutes: entry.value.totalMinutes,
            ))
        .toList()
      ..sort((ProcrastinationCatalogRepetitionStats a, ProcrastinationCatalogRepetitionStats b) =>
          b.cycleCount.compareTo(a.cycleCount));

    final List<ProcrastinationCycleGroupPatternStats> groupStats = groupAgg.entries
        .map((MapEntry<String, _Agg> entry) => ProcrastinationCycleGroupPatternStats(
              cycleGroupId: entry.key,
              name: cycleGroupNames[entry.key] ?? entry.key,
              cycleCount: entry.value.cycleCount,
              totalEvents: entry.value.totalEvents,
              totalMinutes: entry.value.totalMinutes,
            ))
        .toList()
      ..sort((ProcrastinationCycleGroupPatternStats a, ProcrastinationCycleGroupPatternStats b) =>
          b.cycleCount.compareTo(a.cycleCount));

    final List<ProcrastinationCycleSummary> timeRanked = List<ProcrastinationCycleSummary>.of(cycles)
      ..sort((ProcrastinationCycleSummary a, ProcrastinationCycleSummary b) =>
          b.totalMinutes.compareTo(a.totalMinutes));

    return ProcrastinationCyclePatternSummary(
      totalCycles: cycles.length,
      resolvedCycles: resolvedCycles,
      totalEvents: totalEvents,
      totalMinutes: totalMinutes,
      averageEventsPerCycle: totalEvents / cycles.length,
      averageMinutesPerCycle: totalMinutes / cycles.length,
      longestSingleEventMinutes: longestSingleEventMinutes,
      mostRepeatedCatalogItems: catalogStats.take(topCatalogLimit).toList(growable: false),
      mostTimeConsumingCycles: timeRanked.take(topTimeConsumingCyclesLimit).toList(growable: false),
      byCycleGroup: groupStats,
    );
  }
}

class _Agg {
  int cycleCount = 0;
  int totalEvents = 0;
  int totalMinutes = 0;

  void add(ProcrastinationCycleSummary cycle) {
    cycleCount++;
    totalEvents += cycle.eventCount;
    totalMinutes += cycle.totalMinutes;
  }
}
