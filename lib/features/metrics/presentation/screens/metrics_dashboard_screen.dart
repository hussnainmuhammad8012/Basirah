/// Metrics and Insights dashboard (plan section 7.11).
///
/// Sections follow the plan's "Dashboard sections" list: an overview
/// (today/this week/this month/all time, selectable), goals status,
/// requirement resistance, craving patterns, procrastination patterns,
/// cycle repetition analysis (including optional cycle groups), time
/// allocation, and a shortcut into Reports. All wording stays calm and
/// descriptive rather than judgmental (plan section 7.11, "Principles").
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/database/daos/metrics_dao.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../goals/domain/usecases/calculate_goal_progress_usecase.dart';
import '../../../requirements/domain/usecases/calculate_requirement_resistance_usecase.dart';
import '../../domain/usecases/analyze_craving_cycle_patterns_usecase.dart';
import '../../domain/usecases/analyze_procrastination_cycle_patterns_usecase.dart';
import '../controllers/metrics_providers.dart';
import '../widgets/catalog_frequency_list.dart';
import '../widgets/craving_outcome_chart.dart';
import '../widgets/stat_tile.dart';
import '../widgets/time_of_day_chart.dart';

class MetricsDashboardScreen extends ConsumerWidget {
  const MetricsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MetricsTimeRange range = ref.watch(metricsTimeRangeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Metrics & Insights')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: <Widget>[
          _TimeRangeSelector(selected: range),
          const SizedBox(height: AppSpacing.lg),
          _OverviewSection(range: range),
          const SizedBox(height: AppSpacing.lg),
          const _SectionTitle('Goals status'),
          const _GoalsStatusSection(),
          const SizedBox(height: AppSpacing.lg),
          const _SectionTitle('Requirement resistance'),
          const _RequirementResistanceSection(),
          const SizedBox(height: AppSpacing.lg),
          const _SectionTitle('Craving patterns'),
          _CravingPatternsSection(range: range),
          const SizedBox(height: AppSpacing.lg),
          const _SectionTitle('Procrastination patterns'),
          _ProcrastinationPatternsSection(range: range),
          const SizedBox(height: AppSpacing.lg),
          const _SectionTitle('Cycle repetition analysis'),
          _CycleRepetitionSection(range: range),
          const SizedBox(height: AppSpacing.lg),
          const _ReportsShortcutCard(),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(title, style: AppTypography.titleLarge),
    );
  }
}

class _TimeRangeSelector extends ConsumerWidget {
  const _TimeRangeSelector({required this.selected});

  final MetricsTimeRange selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Wrap(
      spacing: AppSpacing.sm,
      children: MetricsTimeRange.values.map((MetricsTimeRange range) {
        final bool isSelected = range == selected;
        return ChoiceChip(
          label: Text(range.label),
          selected: isSelected,
          onSelected: (bool _) => ref.read(metricsTimeRangeProvider.notifier).state = range,
        );
      }).toList(growable: false),
    );
  }
}

class _OverviewSection extends ConsumerWidget {
  const _OverviewSection({required this.range});

  final MetricsTimeRange range;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<MetricsOverview> overviewAsync = ref.watch(metricsOverviewProvider(range));

    return overviewAsync.when(
      loading: () => const BasirahCard(child: LoadingView()),
      error: (Object error, StackTrace stackTrace) => BasirahCard(child: Text('Could not load metrics: $error')),
      data: (MetricsOverview overview) {
        return BasirahCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              StatTileRow(
                tiles: <StatTile>[
                  StatTile(
                    value: '${(overview.cravingOutcomeCounts.survivalRatio * 100).round()}%',
                    label: 'Cravings survived',
                    valueColor: AppColors.success,
                  ),
                  StatTile(
                    value: '${overview.procrastinationStats.eventCount}',
                    label: 'Procrastination events',
                  ),
                  StatTile(
                    value: '${overview.procrastinationStats.totalMinutes}m',
                    label: 'Time procrastinating',
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.md),
              const Text('Time allocation', style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              StatTileRow(
                tiles: <StatTile>[
                  StatTile(value: '${overview.workStats.plannedMinutes}m', label: 'Planned'),
                  StatTile(value: '${overview.workStats.actualMinutes}m', label: 'Actual'),
                  StatTile(value: '${overview.workStats.daysWorked}', label: 'Days worked'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GoalsStatusSection extends ConsumerWidget {
  const _GoalsStatusSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<GoalRiskEntry>> entriesAsync = ref.watch(goalsAtRiskProvider);

    return entriesAsync.when(
      loading: () => const BasirahCard(child: LoadingView()),
      error: (Object error, StackTrace stackTrace) => const SizedBox.shrink(),
      data: (List<GoalRiskEntry> entries) {
        if (entries.isEmpty) {
          return const BasirahCard(child: Text('No active goals yet.'));
        }
        return BasirahCard(
          child: Column(
            children: entries
                .map(
                  (GoalRiskEntry entry) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: InkWell(
                      onTap: () => context.push(RouteNames.goalDetailPath(entry.goal.id)),
                      child: Row(
                        children: <Widget>[
                          Expanded(child: Text(entry.goal.title, style: AppTypography.bodyMedium)),
                          _LikelihoodBadge(label: entry.snapshot.likelihood),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(growable: false),
          ),
        );
      },
    );
  }
}

class _LikelihoodBadge extends StatelessWidget {
  const _LikelihoodBadge({required this.label});

  final GoalLikelihoodLabel label;

  @override
  Widget build(BuildContext context) {
    final (String text, Color color) = switch (label) {
      GoalLikelihoodLabel.onTrack => ('On track', AppColors.success),
      GoalLikelihoodLabel.slightlyAtRisk => ('Slightly at risk', AppColors.warning),
      GoalLikelihoodLabel.highRisk => ('High risk', AppColors.danger),
      GoalLikelihoodLabel.needsReplanning => ('Needs replanning', AppColors.danger),
      GoalLikelihoodLabel.notEnoughData => ('Not enough data', AppColors.subtitle),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: AppTypography.label.copyWith(color: color)),
    );
  }
}

class _RequirementResistanceSection extends ConsumerWidget {
  const _RequirementResistanceSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<RequirementResistanceEntry>> entriesAsync =
        ref.watch(requirementsResistanceRankingProvider);

    return entriesAsync.when(
      loading: () => const BasirahCard(child: LoadingView()),
      error: (Object error, StackTrace stackTrace) => const SizedBox.shrink(),
      data: (List<RequirementResistanceEntry> entries) {
        final List<RequirementResistanceEntry> top = entries.take(5).toList(growable: false);
        if (top.isEmpty) {
          return const BasirahCard(child: Text('No requirements yet.'));
        }
        return BasirahCard(
          child: Column(
            children: top
                .map(
                  (RequirementResistanceEntry entry) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: InkWell(
                      onTap: () => context.push(RouteNames.requirementDetailPath(entry.requirement.id)),
                      child: Row(
                        children: <Widget>[
                          Expanded(child: Text(entry.requirement.title, style: AppTypography.bodyMedium)),
                          Text(
                            '${entry.snapshot.score}/100',
                            style: AppTypography.subtitle.copyWith(
                              color: _resistanceColor(entry.snapshot.level),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(growable: false),
          ),
        );
      },
    );
  }

  Color _resistanceColor(ResistanceLevel level) {
    return switch (level) {
      ResistanceLevel.low => AppColors.success,
      ResistanceLevel.moderate => AppColors.accent,
      ResistanceLevel.high => AppColors.warning,
      ResistanceLevel.veryHigh => AppColors.danger,
    };
  }
}

class _CravingPatternsSection extends ConsumerWidget {
  const _CravingPatternsSection({required this.range});

  final MetricsTimeRange range;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<MetricsOverview> overviewAsync = ref.watch(metricsOverviewProvider(range));

    return overviewAsync.when(
      loading: () => const BasirahCard(child: LoadingView()),
      error: (Object error, StackTrace stackTrace) => const SizedBox.shrink(),
      data: (MetricsOverview overview) {
        return BasirahCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CravingOutcomeChart(counts: overview.cravingOutcomeCounts),
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.md),
              const Text('By hour of day', style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              TimeOfDayChart(buckets: overview.cravingTimeOfDayDistribution),
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.md),
              const Text('Most common', style: AppTypography.titleMedium),
              CatalogFrequencyList(
                items: overview.mostCommonCravingCatalog,
                emptyMessage: 'No cravings logged yet in this range.',
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('Most often unresolved', style: AppTypography.titleMedium),
              CatalogFrequencyList(
                items: overview.mostFailedCravingCatalog,
                emptyMessage: 'No unresolved cravings in this range.',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProcrastinationPatternsSection extends ConsumerWidget {
  const _ProcrastinationPatternsSection({required this.range});

  final MetricsTimeRange range;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<MetricsOverview> overviewAsync = ref.watch(metricsOverviewProvider(range));

    return overviewAsync.when(
      loading: () => const BasirahCard(child: LoadingView()),
      error: (Object error, StackTrace stackTrace) => const SizedBox.shrink(),
      data: (MetricsOverview overview) {
        return BasirahCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Most common', style: AppTypography.titleMedium),
              CatalogFrequencyList(
                items: overview.mostCommonProcrastinationCatalog,
                emptyMessage: 'No procrastination logged yet in this range.',
              ),
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.md),
              const Text('Highest time by requirement', style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              if (overview.procrastinationMinutesByRequirement.isEmpty)
                const Text('No procrastination logged yet in this range.', style: AppTypography.subtitle)
              else
                ...overview.procrastinationMinutesByRequirement.map(
                  (RequirementMinutesRow row) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: <Widget>[
                        Expanded(child: Text(row.title, style: AppTypography.bodyMedium)),
                        Text(
                          '${row.minutes}m \u00b7 ${row.eventCount}x',
                          style: AppTypography.subtitle.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CycleRepetitionSection extends ConsumerWidget {
  const _CycleRepetitionSection({required this.range});

  final MetricsTimeRange range;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<MetricsOverview> overviewAsync = ref.watch(metricsOverviewProvider(range));

    return overviewAsync.when(
      loading: () => const BasirahCard(child: LoadingView()),
      error: (Object error, StackTrace stackTrace) => const SizedBox.shrink(),
      data: (MetricsOverview overview) {
        final CravingCyclePatternSummary craving = overview.cravingCyclePatterns;
        final ProcrastinationCyclePatternSummary procrastination = overview.procrastinationCyclePatterns;

        return BasirahCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Craving cycles', style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              if (craving.totalCycles == 0)
                const Text('No craving cycles yet in this range.', style: AppTypography.subtitle)
              else ...<Widget>[
                StatTileRow(
                  tiles: <StatTile>[
                    StatTile(value: '${craving.totalCycles}', label: 'Cycles'),
                    StatTile(
                      value: craving.averageEventsPerCycle.toStringAsFixed(1),
                      label: 'Avg. events/cycle',
                    ),
                    StatTile(
                      value: '${(craving.failureRatio * 100).round()}%',
                      label: 'Unresolved',
                      valueColor: AppColors.warning,
                    ),
                  ],
                ),
                if (craving.mostRepeatedCatalogItems.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Most repeated: ${craving.mostRepeatedCatalogItems.first.name} '
                    '(${craving.mostRepeatedCatalogItems.first.cycleCount} cycles)',
                    style: AppTypography.subtitle,
                  ),
                ],
              ],
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.md),
              const Text('Procrastination cycles', style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              if (procrastination.totalCycles == 0)
                const Text('No procrastination cycles yet in this range.', style: AppTypography.subtitle)
              else ...<Widget>[
                StatTileRow(
                  tiles: <StatTile>[
                    StatTile(value: '${procrastination.totalCycles}', label: 'Cycles'),
                    StatTile(
                      value: procrastination.averageEventsPerCycle.toStringAsFixed(1),
                      label: 'Avg. events/cycle',
                    ),
                    StatTile(
                      value: '${procrastination.averageMinutesPerCycle.round()}m',
                      label: 'Avg. minutes/cycle',
                    ),
                  ],
                ),
                if (procrastination.mostRepeatedCatalogItems.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Most repeated: ${procrastination.mostRepeatedCatalogItems.first.name} '
                    '(${procrastination.mostRepeatedCatalogItems.first.cycleCount} cycles)',
                    style: AppTypography.subtitle,
                  ),
                ],
              ],
              if (craving.byCycleGroup.isNotEmpty || procrastination.byCycleGroup.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                const Divider(height: 1),
                const SizedBox(height: AppSpacing.md),
                const Text('By cycle group', style: AppTypography.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                ...craving.byCycleGroup.map(
                  (CycleGroupPatternStats g) => _GroupRow(name: g.name, cycleCount: g.cycleCount),
                ),
                ...procrastination.byCycleGroup.map(
                  (ProcrastinationCycleGroupPatternStats g) => _GroupRow(name: g.name, cycleCount: g.cycleCount),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _GroupRow extends StatelessWidget {
  const _GroupRow({required this.name, required this.cycleCount});

  final String name;
  final int cycleCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(name, style: AppTypography.bodyMedium)),
          Text('$cycleCount cycles', style: AppTypography.subtitle),
        ],
      ),
    );
  }
}

class _ReportsShortcutCard extends StatelessWidget {
  const _ReportsShortcutCard();

  @override
  Widget build(BuildContext context) {
    return BasirahCard(
      onTap: () => context.push(RouteNames.reports),
      child: const Row(
        children: <Widget>[
          Icon(Icons.description_outlined, color: AppColors.primary),
          SizedBox(width: AppSpacing.sm),
          Expanded(child: Text('Export a report from these metrics')),
          Icon(Icons.chevron_right, color: AppColors.subtitle),
        ],
      ),
    );
  }
}
