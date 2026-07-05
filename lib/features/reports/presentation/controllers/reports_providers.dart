/// Riverpod providers wiring the Reports Export feature together (plan
/// section 7.12).
///
/// Report *content* generation intentionally lives entirely in this file
/// (not spread across per-report-type provider files): every report type
/// follows the same shape — fetch raw rows via `ReportsDao`/other
/// features' DAOs, map them to domain entities with each feature's own
/// `*Mapper`, then hand the mapped entities to a pure `Build*ReportUseCase`
/// from `domain/usecases`. Keeping the fetch-and-map glue in one place
/// makes it easy to see exactly what each of the eleven report types
/// reads, without hunting across a dozen provider files.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/metrics_dao.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../craving_logs/data/mappers/craving_cycle_mapper.dart';
import '../../../craving_logs/data/mappers/craving_event_mapper.dart';
import '../../../craving_logs/domain/entities/craving_event.dart';
import '../../../craving_logs/presentation/controllers/craving_logs_providers.dart';
import '../../../cycle_groups/data/mappers/cycle_group_mapper.dart';
import '../../../cycle_groups/presentation/controllers/cycle_groups_providers.dart';
import '../../../day_planning/data/mappers/day_commitment_mapper.dart';
import '../../../day_planning/data/mappers/day_plan_mapper.dart';
import '../../../day_planning/data/mappers/day_target_mapper.dart';
import '../../../day_planning/data/mappers/work_entry_mapper.dart';
import '../../../day_planning/domain/entities/day_commitment.dart';
import '../../../day_planning/domain/entities/day_plan.dart';
import '../../../day_planning/domain/entities/day_target.dart';
import '../../../day_planning/domain/entities/work_entry.dart';
import '../../../day_planning/presentation/controllers/day_planning_providers.dart';
import '../../../day_to_day_tasks/domain/entities/day_to_day_task_assignment.dart';
import '../../../day_to_day_tasks/presentation/controllers/day_to_day_tasks_providers.dart';
import '../../../goals/data/mappers/goal_mapper.dart';
import '../../../metrics/domain/usecases/analyze_craving_cycle_patterns_usecase.dart';
import '../../../metrics/domain/usecases/analyze_procrastination_cycle_patterns_usecase.dart';
import '../../../procrastination_logs/data/mappers/procrastination_cycle_mapper.dart';
import '../../../procrastination_logs/data/mappers/procrastination_event_mapper.dart';
import '../../../procrastination_logs/domain/entities/procrastination_event.dart';
import '../../../procrastination_logs/presentation/controllers/procrastination_logs_providers.dart';
import '../../../requirements/data/mappers/requirement_mapper.dart';
import '../../../requirements/domain/entities/requirement.dart';
import '../../../rich_notes/presentation/controllers/attachments_providers.dart';
import '../../data/repositories/reports_repository_impl.dart';
import '../../data/services/report_export_service.dart';
import '../../domain/entities/report_document.dart';
import '../../domain/entities/report_record.dart';
import '../../domain/rendering/markdown_report_renderer.dart';
import '../../domain/rendering/pdf_report_renderer.dart';
import '../../domain/repositories/reports_repository.dart';
import '../../domain/usecases/build_craving_pattern_report_usecase.dart';
import '../../domain/usecases/build_cycle_group_report_usecase.dart';
import '../../domain/usecases/build_cycle_repetition_report_usecase.dart';
import '../../domain/usecases/build_daily_report_usecase.dart';
import '../../domain/usecases/build_date_range_report_usecase.dart';
import '../../domain/usecases/build_goal_report_usecase.dart';
import '../../domain/usecases/build_procrastination_pattern_report_usecase.dart';
import '../../domain/usecases/build_requirement_report_usecase.dart';

final Provider<ReportsRepository> reportsRepositoryProvider = Provider<ReportsRepository>(
  (Ref ref) => ReportsRepositoryImpl(ref.watch(reportsDaoProvider)),
);

final Provider<MarkdownReportRenderer> markdownReportRendererProvider =
    Provider<MarkdownReportRenderer>((Ref ref) => const MarkdownReportRenderer());

final Provider<PdfReportRenderer> pdfReportRendererProvider =
    Provider<PdfReportRenderer>((Ref ref) => const PdfReportRenderer());

final Provider<ReportExportService> reportExportServiceProvider =
    Provider<ReportExportService>((Ref ref) => const ReportExportService());

final StreamProvider<List<ReportRecord>> reportHistoryProvider = StreamProvider<List<ReportRecord>>(
  (Ref ref) => ref.watch(reportsRepositoryProvider).watchRecentReports(),
);

/// Day plans available for the "Daily report" picker, most recent first.
final StreamProvider<List<DayPlan>> recentDayPlansForReportsProvider = StreamProvider<List<DayPlan>>(
  (Ref ref) => ref
      .watch(daysDaoProvider)
      .watchAllDayPlans()
      .map((List<DayPlanRow> rows) => rows.map(DayPlanMapper.fromRow).toList(growable: false)),
);

/// Identifies exactly one report to generate: its type plus whichever
/// scope fields that type needs. Value-equal so `FutureProvider.family`
/// caches correctly and does not regenerate the same report repeatedly.
class ReportRequest {
  const ReportRequest.daily({required this.dayPlanId})
      : reportType = ReportType.daily,
        start = null,
        end = null,
        goalId = null,
        requirementId = null,
        cycleGroupId = null;

  const ReportRequest.dateRange({required ReportType type, required this.start, required this.end})
      : reportType = type,
        dayPlanId = null,
        goalId = null,
        requirementId = null,
        cycleGroupId = null;

  const ReportRequest.goal({required this.goalId})
      : reportType = ReportType.goal,
        dayPlanId = null,
        start = null,
        end = null,
        requirementId = null,
        cycleGroupId = null;

  const ReportRequest.requirement({required this.requirementId})
      : reportType = ReportType.requirement,
        dayPlanId = null,
        start = null,
        end = null,
        goalId = null,
        cycleGroupId = null;

  const ReportRequest.cycleGroup({required this.cycleGroupId})
      : reportType = ReportType.cycleGroup,
        dayPlanId = null,
        start = null,
        end = null,
        goalId = null,
        requirementId = null;

  final ReportType reportType;
  final String? dayPlanId;
  final DateTime? start;
  final DateTime? end;
  final String? goalId;
  final String? requirementId;
  final String? cycleGroupId;

  @override
  bool operator ==(Object other) =>
      other is ReportRequest &&
      other.reportType == reportType &&
      other.dayPlanId == dayPlanId &&
      other.start == start &&
      other.end == end &&
      other.goalId == goalId &&
      other.requirementId == requirementId &&
      other.cycleGroupId == cycleGroupId;

  @override
  int get hashCode =>
      Object.hash(reportType, dayPlanId, start, end, goalId, requirementId, cycleGroupId);
}

/// Generates the content for one [ReportRequest]. This is the single
/// entry point the presentation layer calls; it dispatches to whichever
/// `_buildXReport` helper matches the request's report type.
final FutureProviderFamily<ReportDocument, ReportRequest> reportDocumentProvider =
    FutureProvider.family<ReportDocument, ReportRequest>((Ref ref, ReportRequest request) {
  switch (request.reportType) {
    case ReportType.daily:
      return _buildDailyReport(ref, request.dayPlanId!);
    case ReportType.weekly:
    case ReportType.monthly:
    case ReportType.yearly:
    case ReportType.customRange:
      return _buildDateRangeReport(ref, request.reportType, request.start!, request.end!);
    case ReportType.goal:
      return _buildGoalReport(ref, request.goalId!);
    case ReportType.requirement:
      return _buildRequirementReport(ref, request.requirementId!);
    case ReportType.cravingPattern:
      return _buildCravingPatternReport(ref, request.start!, request.end!);
    case ReportType.procrastinationPattern:
      return _buildProcrastinationPatternReport(ref, request.start!, request.end!);
    case ReportType.cycleRepetition:
      return _buildCycleRepetitionReport(ref, request.start!, request.end!);
    case ReportType.cycleGroup:
      return _buildCycleGroupReport(ref, request.cycleGroupId!);
  }
});

Future<Map<String, String>> _cravingCatalogNames(Ref ref) async {
  final items = await ref.watch(activeCravingCatalogProvider.future);
  return <String, String>{for (final item in items) item.id: item.name};
}

Future<Map<String, String>> _procrastinationCatalogNames(Ref ref) async {
  final items = await ref.watch(activeProcrastinationCatalogProvider.future);
  return <String, String>{for (final item in items) item.id: item.name};
}

Future<Map<String, String>> _cycleGroupNames(Ref ref) async {
  final groups = await ref.watch(activeCycleGroupsProvider.future);
  return <String, String>{for (final group in groups) group.id: group.name};
}

Future<Map<String, String>> _goalTitles(Ref ref, Iterable<String> ids) async {
  final dao = ref.watch(goalsDaoProvider);
  final Map<String, String> titles = <String, String>{};
  for (final String id in ids.toSet()) {
    final row = await dao.getGoalById(id);
    if (row != null) {
      titles[id] = row.title;
    }
  }
  return titles;
}

Future<Map<String, String>> _requirementTitles(Ref ref, Iterable<String> ids) async {
  final dao = ref.watch(requirementsDaoProvider);
  final Map<String, String> titles = <String, String>{};
  for (final String id in ids.toSet()) {
    final row = await dao.getRequirementById(id);
    if (row != null) {
      titles[id] = row.title;
    }
  }
  return titles;
}

Future<ReportDocument> _buildDailyReport(Ref ref, String dayPlanId) async {
  final daysDao = ref.watch(daysDaoProvider);
  final reportsDao = ref.watch(reportsDaoProvider);
  final attachmentsDao = ref.watch(attachmentsDaoProvider);
  final fileService = ref.watch(attachmentFileServiceProvider);

  final dayPlanRow = await daysDao.getDayPlanById(dayPlanId);
  if (dayPlanRow == null) {
    throw StateError('Day plan not found: $dayPlanId');
  }

  final dayToDayTasks = await ref.read(dayToDayTasksRepositoryProvider).getAssignmentsForDay(dayPlanId);

  final targets = (await reportsDao.getDayTargetsForDay(dayPlanId)).map(DayTargetMapper.fromRow).toList(growable: false);
  final commitments =
      (await reportsDao.getDayCommitmentsForDay(dayPlanId)).map(DayCommitmentMapper.fromRow).toList(growable: false);
  final workEntries =
      (await reportsDao.getWorkEntriesForDay(dayPlanId)).map(WorkEntryMapper.fromRow).toList(growable: false);
  final cravingEvents =
      (await reportsDao.getCravingEventsForDay(dayPlanId)).map(CravingEventMapper.fromRow).toList(growable: false);
  final cravingCycles =
      (await reportsDao.getCravingCyclesForDay(dayPlanId)).map(CravingCycleMapper.fromRow).toList(growable: false);
  final procrastinationEvents = (await reportsDao.getProcrastinationEventsForDay(dayPlanId))
      .map(ProcrastinationEventMapper.fromRow)
      .toList(growable: false);
  final procrastinationCycles = (await reportsDao.getProcrastinationCyclesForDay(dayPlanId))
      .map(ProcrastinationCycleMapper.fromRow)
      .toList(growable: false);

  final Set<String> goalIds = <String?>{
    ...targets.map((DayTarget t) => t.goalId),
    ...workEntries.map((WorkEntry w) => w.goalId),
    ...cravingEvents.map((CravingEvent e) => e.goalId),
    ...procrastinationEvents.map((ProcrastinationEvent e) => e.goalId),
  }.whereType<String>().toSet();
  final Set<String> requirementIds = <String?>{
    ...targets.map((DayTarget t) => t.requirementId),
    ...workEntries.map((WorkEntry w) => w.requirementId),
    ...cravingEvents.map((CravingEvent e) => e.requirementId),
    ...procrastinationEvents.map((ProcrastinationEvent e) => e.requirementId),
  }.whereType<String>().toSet();

  final Map<String, List<String>> cravingEventImagePaths = <String, List<String>>{};
  for (final CravingEvent event in cravingEvents) {
    final rows = await attachmentsDao.getAttachmentsForOwner('craving_event', event.id);
    final List<String> paths = <String>[];
    for (final row in rows) {
      final String absPath = await fileService.resolveAbsolutePath(row.relativePath);
      paths.add(absPath);
    }
    if (paths.isNotEmpty) {
      cravingEventImagePaths[event.id] = paths;
    }
  }

  final Map<String, List<String>> procrastinationEventImagePaths = <String, List<String>>{};
  for (final ProcrastinationEvent event in procrastinationEvents) {
    final rows = await attachmentsDao.getAttachmentsForOwner('procrastination_event', event.id);
    final List<String> paths = <String>[];
    for (final row in rows) {
      final String absPath = await fileService.resolveAbsolutePath(row.relativePath);
      paths.add(absPath);
    }
    if (paths.isNotEmpty) {
      procrastinationEventImagePaths[event.id] = paths;
    }
  }

  return const BuildDailyReportUseCase()(
    dayPlan: DayPlanMapper.fromRow(dayPlanRow),
    targets: targets,
    commitments: commitments,
    workEntries: workEntries,
    cravingEvents: cravingEvents,
    cravingCycles: cravingCycles,
    procrastinationEvents: procrastinationEvents,
    procrastinationCycles: procrastinationCycles,
    dayToDayTasks: dayToDayTasks,
    goalTitles: await _goalTitles(ref, goalIds),
    requirementTitles: await _requirementTitles(ref, requirementIds),
    cravingCatalogNames: await _cravingCatalogNames(ref),
    procrastinationCatalogNames: await _procrastinationCatalogNames(ref),
    cravingEventImagePaths: cravingEventImagePaths,
    procrastinationEventImagePaths: procrastinationEventImagePaths,
  );
}

String _dateRangeReportTitle(ReportType type) => switch (type) {
      ReportType.weekly => 'Weekly Report',
      ReportType.monthly => 'Monthly Report',
      ReportType.yearly => 'Yearly Report',
      ReportType.customRange => 'Custom Range Report',
      _ => 'Report',
    };

Future<ReportDocument> _buildDateRangeReport(Ref ref, ReportType type, DateTime start, DateTime end) async {
  final reportsDao = ref.watch(reportsDaoProvider);
  final metricsDao = ref.watch(metricsDaoProvider);

  final dayPlans = (await reportsDao.getDayPlansInRange(start, end)).map(DayPlanMapper.fromRow).toList(growable: false);

  final List<DayTarget> dayTargets = <DayTarget>[];
  final List<DayCommitment> dayCommitments = <DayCommitment>[];
  final List<DayToDayTaskAssignment> dayToDayTasks = <DayToDayTaskAssignment>[];
  for (final DayPlan dayPlan in dayPlans) {
    dayTargets.addAll((await reportsDao.getDayTargetsForDay(dayPlan.id)).map(DayTargetMapper.fromRow));
    dayCommitments.addAll((await reportsDao.getDayCommitmentsForDay(dayPlan.id)).map(DayCommitmentMapper.fromRow));
    dayToDayTasks.addAll(await ref.read(dayToDayTasksRepositoryProvider).getAssignmentsForDay(dayPlan.id));
  }

  final cravingEvents =
      (await reportsDao.getCravingEventsInRange(start, end)).map(CravingEventMapper.fromRow).toList(growable: false);
  final procrastinationEvents = (await reportsDao.getProcrastinationEventsInRange(start, end))
      .map(ProcrastinationEventMapper.fromRow)
      .toList(growable: false);

  final cravingCatalogNames = await _cravingCatalogNames(ref);
  final procrastinationCatalogNames = await _procrastinationCatalogNames(ref);
  final cycleGroupNames = await _cycleGroupNames(ref);

  final cravingCyclePatterns = const AnalyzeCravingCyclePatternsUseCase()(
    await metricsDao.getCravingCycleSummaries(since: start, until: end),
    catalogNames: cravingCatalogNames,
    cycleGroupNames: cycleGroupNames,
  );
  final procrastinationCyclePatterns = const AnalyzeProcrastinationCyclePatternsUseCase()(
    await metricsDao.getProcrastinationCycleSummaries(since: start, until: end),
    catalogNames: procrastinationCatalogNames,
    cycleGroupNames: cycleGroupNames,
  );

  final goalIds = dayTargets.map((DayTarget t) => t.goalId).whereType<String>().toSet();
  final requirementIds = dayTargets.map((DayTarget t) => t.requirementId).whereType<String>().toSet();

  final mostCommonCravingCatalog = await metricsDao.mostCommonCravingCatalog(since: start, until: end);
  final mostCommonProcrastinationCatalog =
      await metricsDao.mostCommonProcrastinationCatalog(since: start, until: end);

  return const BuildDateRangeReportUseCase()(
    title: _dateRangeReportTitle(type),
    start: start,
    endExclusive: end,
    dayPlans: dayPlans,
    dayTargets: dayTargets,
    dayCommitments: dayCommitments,
    cravingEvents: cravingEvents,
    procrastinationEvents: procrastinationEvents,
    cravingCyclePatterns: cravingCyclePatterns,
    procrastinationCyclePatterns: procrastinationCyclePatterns,
    mostCommonCravingCatalog: mostCommonCravingCatalog,
    mostCommonProcrastinationCatalog: mostCommonProcrastinationCatalog,
    dayToDayTasks: dayToDayTasks,
    goalTitles: await _goalTitles(ref, goalIds),
    requirementTitles: await _requirementTitles(ref, requirementIds),
    cravingCatalogNames: cravingCatalogNames,
    procrastinationCatalogNames: procrastinationCatalogNames,
  );
}

Future<ReportDocument> _buildGoalReport(Ref ref, String goalId) async {
  final goalsDao = ref.watch(goalsDaoProvider);
  final requirementsDao = ref.watch(requirementsDaoProvider);
  final reportsDao = ref.watch(reportsDaoProvider);

  final goalRow = await goalsDao.getGoalById(goalId);
  if (goalRow == null) {
    throw StateError('Goal not found: $goalId');
  }

  final requirements = (await requirementsDao.watchRequirementsForGoal(goalId).first)
      .map(RequirementMapper.fromRow)
      .toList(growable: false);
  final workEntries =
      (await reportsDao.getWorkEntriesForGoal(goalId)).map(WorkEntryMapper.fromRow).toList(growable: false);
  final cravingEvents =
      (await reportsDao.getCravingEventsForGoal(goalId)).map(CravingEventMapper.fromRow).toList(growable: false);
  final cravingCycles =
      (await reportsDao.getCravingCyclesForGoal(goalId)).map(CravingCycleMapper.fromRow).toList(growable: false);
  final procrastinationEvents = (await reportsDao.getProcrastinationEventsForGoal(goalId))
      .map(ProcrastinationEventMapper.fromRow)
      .toList(growable: false);
  final procrastinationCycles = (await reportsDao.getProcrastinationCyclesForGoal(goalId))
      .map(ProcrastinationCycleMapper.fromRow)
      .toList(growable: false);

  final Map<String, List<DayToDayTaskAssignment>> dayTasksByPlanId = <String, List<DayToDayTaskAssignment>>{};
  final Map<String, String> daySummariesByPlanId = <String, String>{};
  for (final WorkEntry w in workEntries) {
    if (w.dayPlanId != null) {
      if (!dayTasksByPlanId.containsKey(w.dayPlanId)) {
        dayTasksByPlanId[w.dayPlanId!] =
            await ref.read(dayToDayTasksRepositoryProvider).getAssignmentsForDay(w.dayPlanId!);
      }
      if (!daySummariesByPlanId.containsKey(w.dayPlanId)) {
        final plan = await ref.read(dayPlanningRepositoryProvider).getDayPlanById(w.dayPlanId!);
        if (plan != null && plan.summary != null) {
          daySummariesByPlanId[w.dayPlanId!] = plan.summary!;
        }
      }
    }
  }

  return const BuildGoalReportUseCase()(
    goal: GoalMapper.fromRow(goalRow),
    requirements: requirements,
    workEntries: workEntries,
    cravingEvents: cravingEvents,
    cravingCycles: cravingCycles,
    procrastinationEvents: procrastinationEvents,
    procrastinationCycles: procrastinationCycles,
    dayTasksByPlanId: dayTasksByPlanId,
    daySummariesByPlanId: daySummariesByPlanId,
    cravingCatalogNames: await _cravingCatalogNames(ref),
    procrastinationCatalogNames: await _procrastinationCatalogNames(ref),
  );
}

Future<ReportDocument> _buildRequirementReport(Ref ref, String requirementId) async {
  final requirementsDao = ref.watch(requirementsDaoProvider);
  final reportsDao = ref.watch(reportsDaoProvider);

  final requirementRow = await requirementsDao.getRequirementById(requirementId);
  if (requirementRow == null) {
    throw StateError('Requirement not found: $requirementId');
  }
  final requirement = RequirementMapper.fromRow(requirementRow);

  Requirement? parent;
  if (requirement.parentRequirementId != null) {
    final parentRow = await requirementsDao.getRequirementById(requirement.parentRequirementId!);
    parent = parentRow == null ? null : RequirementMapper.fromRow(parentRow);
  }

  final children = (await requirementsDao.watchChildRequirements(requirementId).first)
      .map(RequirementMapper.fromRow)
      .toList(growable: false);
  final workEntries = (await reportsDao.getWorkEntriesForRequirement(requirementId))
      .map(WorkEntryMapper.fromRow)
      .toList(growable: false);
  final cravingEvents = (await reportsDao.getCravingEventsForRequirement(requirementId))
      .map(CravingEventMapper.fromRow)
      .toList(growable: false);
  final cravingCycles = (await reportsDao.getCravingCyclesForRequirement(requirementId))
      .map(CravingCycleMapper.fromRow)
      .toList(growable: false);
  final procrastinationEvents = (await reportsDao.getProcrastinationEventsForRequirement(requirementId))
      .map(ProcrastinationEventMapper.fromRow)
      .toList(growable: false);
  final procrastinationCycles = (await reportsDao.getProcrastinationCyclesForRequirement(requirementId))
      .map(ProcrastinationCycleMapper.fromRow)
      .toList(growable: false);

  final Map<String, List<DayToDayTaskAssignment>> dayTasksByPlanId = <String, List<DayToDayTaskAssignment>>{};
  final Map<String, String> daySummariesByPlanId = <String, String>{};
  for (final WorkEntry w in workEntries) {
    if (w.dayPlanId != null) {
      if (!dayTasksByPlanId.containsKey(w.dayPlanId)) {
        dayTasksByPlanId[w.dayPlanId!] =
            await ref.read(dayToDayTasksRepositoryProvider).getAssignmentsForDay(w.dayPlanId!);
      }
      if (!daySummariesByPlanId.containsKey(w.dayPlanId)) {
        final plan = await ref.read(dayPlanningRepositoryProvider).getDayPlanById(w.dayPlanId!);
        if (plan != null && plan.summary != null) {
          daySummariesByPlanId[w.dayPlanId!] = plan.summary!;
        }
      }
    }
  }

  return const BuildRequirementReportUseCase()(
    requirement: requirement,
    parent: parent,
    children: children,
    workEntries: workEntries,
    cravingEvents: cravingEvents,
    cravingCycles: cravingCycles,
    procrastinationEvents: procrastinationEvents,
    procrastinationCycles: procrastinationCycles,
    dayTasksByPlanId: dayTasksByPlanId,
    daySummariesByPlanId: daySummariesByPlanId,
    cravingCatalogNames: await _cravingCatalogNames(ref),
    procrastinationCatalogNames: await _procrastinationCatalogNames(ref),
  );
}

Future<ReportDocument> _buildCravingPatternReport(Ref ref, DateTime start, DateTime end) async {
  final metricsDao = ref.watch(metricsDaoProvider);

  return const BuildCravingPatternReportUseCase()(
    start: start,
    endExclusive: end,
    outcomeCounts: await metricsDao.getOverallCravingOutcomeCounts(since: start, until: end),
    mostCommon: await metricsDao.mostCommonCravingCatalog(since: start, until: end),
    mostFailed: await metricsDao.mostFailedCravingCatalog(since: start, until: end),
    timeOfDayDistribution: await metricsDao.cravingTimeOfDayDistribution(since: start, until: end),
  );
}

Future<ReportDocument> _buildProcrastinationPatternReport(Ref ref, DateTime start, DateTime end) async {
  final metricsDao = ref.watch(metricsDaoProvider);

  return const BuildProcrastinationPatternReportUseCase()(
    start: start,
    endExclusive: end,
    stats: await metricsDao.getOverallProcrastinationStats(since: start, until: end),
    mostCommon: await metricsDao.mostCommonProcrastinationCatalog(since: start, until: end),
    minutesByRequirement: await metricsDao.procrastinationMinutesByRequirement(since: start, until: end),
  );
}

Future<ReportDocument> _buildCycleRepetitionReport(Ref ref, DateTime start, DateTime end) async {
  final metricsDao = ref.watch(metricsDaoProvider);
  final cravingCatalogNames = await _cravingCatalogNames(ref);
  final procrastinationCatalogNames = await _procrastinationCatalogNames(ref);
  final cycleGroupNames = await _cycleGroupNames(ref);

  final craving = const AnalyzeCravingCyclePatternsUseCase()(
    await metricsDao.getCravingCycleSummaries(since: start, until: end),
    catalogNames: cravingCatalogNames,
    cycleGroupNames: cycleGroupNames,
  );
  final procrastination = const AnalyzeProcrastinationCyclePatternsUseCase()(
    await metricsDao.getProcrastinationCycleSummaries(since: start, until: end),
    catalogNames: procrastinationCatalogNames,
    cycleGroupNames: cycleGroupNames,
  );

  return const BuildCycleRepetitionReportUseCase()(
    start: start,
    endExclusive: end,
    craving: craving,
    procrastination: procrastination,
  );
}

Future<ReportDocument> _buildCycleGroupReport(Ref ref, String cycleGroupId) async {
  final urgeLogsDao = ref.watch(urgeLogsDaoProvider);
  final metricsDao = ref.watch(metricsDaoProvider);

  final groupRow = await urgeLogsDao.getCycleGroupById(cycleGroupId);
  if (groupRow == null) {
    throw StateError('Cycle group not found: $cycleGroupId');
  }

  final allCravingCycles = await metricsDao.getCravingCycleSummaries();
  final allProcrastinationCycles = await metricsDao.getProcrastinationCycleSummaries();
  final cravingInGroup =
      allCravingCycles.where((CravingCycleSummary c) => c.cycleGroupId == cycleGroupId).toList(growable: false);
  final procrastinationInGroup = allProcrastinationCycles
      .where((ProcrastinationCycleSummary c) => c.cycleGroupId == cycleGroupId)
      .toList(growable: false);

  return const BuildCycleGroupReportUseCase()(
    group: CycleGroupMapper.fromRow(groupRow),
    craving: const AnalyzeCravingCyclePatternsUseCase()(cravingInGroup),
    procrastination: const AnalyzeProcrastinationCyclePatternsUseCase()(procrastinationInGroup),
  );
}
