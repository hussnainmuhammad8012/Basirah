/// Riverpod providers wiring the Metrics and Insights dashboard together
/// (plan section 7.11).
///
/// The dashboard aggregates data owned by several other features (goals,
/// requirements, day planning, craving/procrastination logs) through
/// `MetricsDao`, plus this feature's own pure pattern-analysis use cases.
/// Everything here is read-only: this feature never writes to the
/// database, so there is no repository layer, only providers.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/daos/metrics_dao.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../craving_logs/domain/entities/craving_catalog_item.dart';
import '../../../craving_logs/presentation/controllers/craving_logs_providers.dart';
import '../../../cycle_groups/domain/entities/cycle_group.dart';
import '../../../cycle_groups/presentation/controllers/cycle_groups_providers.dart';
import '../../../goals/domain/entities/goal.dart';
import '../../../goals/domain/usecases/calculate_goal_progress_usecase.dart';
import '../../../goals/presentation/controllers/goals_providers.dart';
import '../../../procrastination_logs/domain/entities/procrastination_catalog_item.dart';
import '../../../procrastination_logs/presentation/controllers/procrastination_logs_providers.dart';
import '../../../requirements/domain/entities/requirement.dart';
import '../../../requirements/domain/usecases/calculate_requirement_resistance_usecase.dart';
import '../../../requirements/presentation/controllers/requirements_providers.dart';
import '../../domain/usecases/analyze_craving_cycle_patterns_usecase.dart';
import '../../domain/usecases/analyze_procrastination_cycle_patterns_usecase.dart';

/// Time window for the dashboard's aggregate queries (plan section 7.11,
/// "Dashboard sections": "Today" / "This week").
enum MetricsTimeRange { today, thisWeek, thisMonth, allTime }

extension MetricsTimeRangeX on MetricsTimeRange {
  String get label => switch (this) {
        MetricsTimeRange.today => 'Today',
        MetricsTimeRange.thisWeek => 'This week',
        MetricsTimeRange.thisMonth => 'This month',
        MetricsTimeRange.allTime => 'All time',
      };

  DateTime since(DateTime now) => switch (this) {
        MetricsTimeRange.today => DateTimeUtils.localDateOnly(now),
        MetricsTimeRange.thisWeek => DateTimeUtils.startOfWeek(now),
        MetricsTimeRange.thisMonth => DateTimeUtils.startOfMonth(now),
        MetricsTimeRange.allTime => epoch,
      };
}

/// Currently selected dashboard time range. Defaults to "this week" per
/// plan section 7.11's dashboard section ordering (Today, then This week).
final StateProvider<MetricsTimeRange> metricsTimeRangeProvider =
    StateProvider<MetricsTimeRange>((Ref ref) => MetricsTimeRange.thisWeek);

final Provider<AnalyzeCravingCyclePatternsUseCase> analyzeCravingCyclePatternsUseCaseProvider =
    Provider<AnalyzeCravingCyclePatternsUseCase>(
  (Ref ref) => const AnalyzeCravingCyclePatternsUseCase(),
);

final Provider<AnalyzeProcrastinationCyclePatternsUseCase> analyzeProcrastinationCyclePatternsUseCaseProvider =
    Provider<AnalyzeProcrastinationCyclePatternsUseCase>(
  (Ref ref) => const AnalyzeProcrastinationCyclePatternsUseCase(),
);

/// Bundles every aggregate the dashboard needs for one time range so the
/// screen can await a single provider instead of juggling a dozen
/// separate futures.
class MetricsOverview {
  const MetricsOverview({
    required this.workStats,
    required this.cravingOutcomeCounts,
    required this.procrastinationStats,
    required this.mostCommonCravingCatalog,
    required this.mostFailedCravingCatalog,
    required this.mostCommonProcrastinationCatalog,
    required this.procrastinationMinutesByRequirement,
    required this.cravingTimeOfDayDistribution,
    required this.cravingCyclePatterns,
    required this.procrastinationCyclePatterns,
  });

  final WorkStats workStats;
  final CravingOutcomeCounts cravingOutcomeCounts;
  final ProcrastinationStats procrastinationStats;
  final List<CatalogFrequency> mostCommonCravingCatalog;
  final List<CatalogFrequency> mostFailedCravingCatalog;
  final List<CatalogFrequency> mostCommonProcrastinationCatalog;
  final List<RequirementMinutesRow> procrastinationMinutesByRequirement;
  final List<HourBucketCount> cravingTimeOfDayDistribution;
  final CravingCyclePatternSummary cravingCyclePatterns;
  final ProcrastinationCyclePatternSummary procrastinationCyclePatterns;
}

final FutureProviderFamily<MetricsOverview, MetricsTimeRange> metricsOverviewProvider =
    FutureProvider.family<MetricsOverview, MetricsTimeRange>((Ref ref, MetricsTimeRange range) async {
  final MetricsDao dao = ref.watch(metricsDaoProvider);
  final DateTime since = range.since(DateTime.now());

  final List<CravingCatalogItem> cravingCatalog = await ref.watch(activeCravingCatalogProvider.future);
  final List<ProcrastinationCatalogItem> procrastinationCatalog =
      await ref.watch(activeProcrastinationCatalogProvider.future);
  final List<CycleGroup> cycleGroups = await ref.watch(activeCycleGroupsProvider.future);

  final Map<String, String> cravingCatalogNames = <String, String>{
    for (final CravingCatalogItem item in cravingCatalog) item.id: item.name,
  };
  final Map<String, String> procrastinationCatalogNames = <String, String>{
    for (final ProcrastinationCatalogItem item in procrastinationCatalog) item.id: item.name,
  };
  final Map<String, String> cycleGroupNames = <String, String>{
    for (final CycleGroup group in cycleGroups) group.id: group.name,
  };

  final List<WorkStats> workStatsResult = <WorkStats>[];
  final List<CravingOutcomeCounts> cravingOutcomeResult = <CravingOutcomeCounts>[];
  final List<ProcrastinationStats> procrastinationStatsResult = <ProcrastinationStats>[];
  final List<List<CatalogFrequency>> commonCravingResult = <List<CatalogFrequency>>[];
  final List<List<CatalogFrequency>> failedCravingResult = <List<CatalogFrequency>>[];
  final List<List<CatalogFrequency>> commonProcrastinationResult = <List<CatalogFrequency>>[];
  final List<List<RequirementMinutesRow>> procrastinationByRequirementResult = <List<RequirementMinutesRow>>[];
  final List<List<HourBucketCount>> timeOfDayResult = <List<HourBucketCount>>[];
  final List<List<CravingCycleSummary>> cravingCyclesResult = <List<CravingCycleSummary>>[];
  final List<List<ProcrastinationCycleSummary>> procrastinationCyclesResult = <List<ProcrastinationCycleSummary>>[];

  await Future.wait(<Future<void>>[
    dao.getOverallWorkStats(since: since).then(workStatsResult.add),
    dao.getOverallCravingOutcomeCounts(since: since).then(cravingOutcomeResult.add),
    dao.getOverallProcrastinationStats(since: since).then(procrastinationStatsResult.add),
    dao.mostCommonCravingCatalog(since: since).then(commonCravingResult.add),
    dao.mostFailedCravingCatalog(since: since).then(failedCravingResult.add),
    dao.mostCommonProcrastinationCatalog(since: since).then(commonProcrastinationResult.add),
    dao.procrastinationMinutesByRequirement(since: since).then(procrastinationByRequirementResult.add),
    dao.cravingTimeOfDayDistribution(since: since).then(timeOfDayResult.add),
    dao.getCravingCycleSummaries(since: since).then(cravingCyclesResult.add),
    dao.getProcrastinationCycleSummaries(since: since).then(procrastinationCyclesResult.add),
  ]);

  final CravingCyclePatternSummary cravingCyclePatterns =
      ref.watch(analyzeCravingCyclePatternsUseCaseProvider).call(
            cravingCyclesResult.single,
            catalogNames: cravingCatalogNames,
            cycleGroupNames: cycleGroupNames,
          );
  final ProcrastinationCyclePatternSummary procrastinationCyclePatterns =
      ref.watch(analyzeProcrastinationCyclePatternsUseCaseProvider).call(
            procrastinationCyclesResult.single,
            catalogNames: procrastinationCatalogNames,
            cycleGroupNames: cycleGroupNames,
          );

  return MetricsOverview(
    workStats: workStatsResult.single,
    cravingOutcomeCounts: cravingOutcomeResult.single,
    procrastinationStats: procrastinationStatsResult.single,
    mostCommonCravingCatalog: commonCravingResult.single,
    mostFailedCravingCatalog: failedCravingResult.single,
    mostCommonProcrastinationCatalog: commonProcrastinationResult.single,
    procrastinationMinutesByRequirement: procrastinationByRequirementResult.single,
    cravingTimeOfDayDistribution: timeOfDayResult.single,
    cravingCyclePatterns: cravingCyclePatterns,
    procrastinationCyclePatterns: procrastinationCyclePatterns,
  );
});

/// One goal paired with its computed progress/likelihood snapshot, for the
/// dashboard's "Goals status" section.
class GoalRiskEntry {
  const GoalRiskEntry({required this.goal, required this.snapshot});

  final Goal goal;
  final GoalProgressSnapshot snapshot;
}

final FutureProvider<List<GoalRiskEntry>> goalsAtRiskProvider = FutureProvider<List<GoalRiskEntry>>((Ref ref) async {
  final List<Goal> goals = await ref.watch(allGoalsProvider.future);
  final CalculateGoalProgressUseCase useCase = ref.watch(calculateGoalProgressUseCaseProvider);

  final List<GoalRiskEntry> entries = <GoalRiskEntry>[];
  for (final Goal goal in goals) {
    if (goal.status == GoalStatus.completed || goal.status == GoalStatus.abandoned) {
      continue;
    }
    final List<Requirement> requirements = await ref.watch(requirementsForGoalProvider(goal.id).future);
    entries.add(GoalRiskEntry(goal: goal, snapshot: useCase(goal: goal, requirements: requirements)));
  }

  // Riskiest first so the dashboard surfaces what needs attention.
  const List<GoalLikelihoodLabel> severityOrder = <GoalLikelihoodLabel>[
    GoalLikelihoodLabel.needsReplanning,
    GoalLikelihoodLabel.highRisk,
    GoalLikelihoodLabel.slightlyAtRisk,
    GoalLikelihoodLabel.notEnoughData,
    GoalLikelihoodLabel.onTrack,
  ];
  entries.sort((GoalRiskEntry a, GoalRiskEntry b) =>
      severityOrder.indexOf(a.snapshot.likelihood).compareTo(severityOrder.indexOf(b.snapshot.likelihood)));
  return entries;
});

/// One requirement paired with its computed resistance snapshot, for the
/// dashboard's "Requirement resistance" section.
class RequirementResistanceEntry {
  const RequirementResistanceEntry({required this.requirement, required this.snapshot});

  final Requirement requirement;
  final RequirementResistanceSnapshot snapshot;
}

final FutureProvider<List<RequirementResistanceEntry>> requirementsResistanceRankingProvider =
    FutureProvider<List<RequirementResistanceEntry>>((Ref ref) async {
  final List<Requirement> requirements = await ref.watch(allRequirementsProvider.future);
  final MetricsDao dao = ref.watch(metricsDaoProvider);
  final CalculateRequirementResistanceUseCase useCase = ref.watch(calculateRequirementResistanceUseCaseProvider);

  final List<RequirementResistanceEntry> entries = <RequirementResistanceEntry>[];
  for (final Requirement requirement in requirements) {
    final ProcrastinationStats procrastinationStats =
        await dao.getRequirementProcrastinationStats(requirement.id);
    final CravingOutcomeCounts cravingCounts = await dao.getRequirementCravingOutcomeCounts(requirement.id);
    final WorkStats workStats = await dao.getRequirementWorkStats(requirement.id);
    final int plannedNotCompletedDays = await dao.countPlannedNotCompletedDayTargets(requirement.id);

    final RequirementResistanceSnapshot snapshot = useCase(
      procrastinationMinutes: procrastinationStats.totalMinutes,
      procrastinationEventCount: procrastinationStats.eventCount,
      failedOrGreyCravingCount: cravingCounts.failed + cravingCounts.grey,
      averageQualityRating: workStats.averageQuality,
      plannedNotCompletedDays: plannedNotCompletedDays,
    );
    entries.add(RequirementResistanceEntry(requirement: requirement, snapshot: snapshot));
  }

  entries.sort((RequirementResistanceEntry a, RequirementResistanceEntry b) =>
      b.snapshot.score.compareTo(a.snapshot.score));
  return entries;
});
