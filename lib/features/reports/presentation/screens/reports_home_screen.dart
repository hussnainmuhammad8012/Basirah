/// Reports Export screen (plan section 7.12).
///
/// A single screen covers picking a report type and its scope, previewing
/// the generated content, and exporting it — rather than splitting
/// "create" and "preview" across two routes — since every report type
/// needs a different, usually small, scope picker and the preview itself
/// is lightweight (selectable text for Markdown, a short summary for
/// PDF). This keeps the whole flow easy to follow in one place.
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_settings_keys.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/confirmation_sheet.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../cycle_groups/domain/entities/cycle_group.dart';
import '../../../cycle_groups/presentation/controllers/cycle_groups_providers.dart';
import '../../../day_planning/domain/entities/day_plan.dart';
import '../../../goals/domain/entities/goal.dart';
import '../../../goals/presentation/controllers/goals_providers.dart';
import '../../../requirements/domain/entities/requirement.dart';
import '../../../requirements/presentation/controllers/requirements_providers.dart';
import '../../data/services/report_export_service.dart';
import '../../domain/entities/report_document.dart';
import '../../domain/entities/report_record.dart';
import '../../domain/rendering/report_format_utils.dart';
import '../controllers/reports_providers.dart';

const Map<ReportType, String> _reportTypeLabels = <ReportType, String>{
  ReportType.daily: 'Daily report',
  ReportType.weekly: 'Weekly report',
  ReportType.monthly: 'Monthly report',
  ReportType.yearly: 'Yearly report',
  ReportType.customRange: 'Custom date range report',
  ReportType.goal: 'Goal report',
  ReportType.requirement: 'Requirement report',
  ReportType.cravingPattern: 'Craving pattern report',
  ReportType.procrastinationPattern: 'Procrastination pattern report',
  ReportType.cycleRepetition: 'Cycle repetition report',
  ReportType.cycleGroup: 'Cycle group report',
};

const Set<ReportType> _dateRangeTypes = <ReportType>{
  ReportType.weekly,
  ReportType.monthly,
  ReportType.yearly,
  ReportType.customRange,
  ReportType.cravingPattern,
  ReportType.procrastinationPattern,
  ReportType.cycleRepetition,
};

class ReportsHomeScreen extends ConsumerStatefulWidget {
  const ReportsHomeScreen({super.key});

  @override
  ConsumerState<ReportsHomeScreen> createState() => _ReportsHomeScreenState();
}

class _ReportsHomeScreenState extends ConsumerState<ReportsHomeScreen> {
  ReportType _type = ReportType.weekly;
  ReportFormat _format = ReportFormat.markdown;

  late DateTime _start;
  late DateTime _end;
  String? _dayPlanId;
  String? _goalId;
  String? _requirementId;
  String? _cycleGroupId;

  ReportRequest? _activeRequest;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _start = DateTimeUtils.startOfWeek(now);
    _end = _start.add(const Duration(days: 7));
  }

  bool get _needsDayPlan => _type == ReportType.daily;
  bool get _needsDateRange => _dateRangeTypes.contains(_type);
  bool get _needsGoal => _type == ReportType.goal;
  bool get _needsRequirement => _type == ReportType.requirement;
  bool get _needsCycleGroup => _type == ReportType.cycleGroup;

  bool get _canGenerate {
    if (_needsDayPlan) return _dayPlanId != null;
    if (_needsDateRange) return _start.isBefore(_end);
    if (_needsGoal) return _goalId != null;
    if (_needsRequirement) return _requirementId != null;
    if (_needsCycleGroup) return _cycleGroupId != null;
    return false;
  }

  void _generate() {
    setState(() {
      if (_needsDayPlan) {
        _activeRequest = ReportRequest.daily(dayPlanId: _dayPlanId!);
      } else if (_needsDateRange) {
        _activeRequest = ReportRequest.dateRange(type: _type, start: _start, end: _end);
      } else if (_needsGoal) {
        _activeRequest = ReportRequest.goal(goalId: _goalId!);
      } else if (_needsRequirement) {
        _activeRequest = ReportRequest.requirement(requirementId: _requirementId!);
      } else if (_needsCycleGroup) {
        _activeRequest = ReportRequest.cycleGroup(cycleGroupId: _cycleGroupId!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: <Widget>[
          const Text('Create a report', style: AppTypography.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          BasirahCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                DropdownButtonFormField<ReportType>(
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: 'Report type'),
                  items: _reportTypeLabels.entries
                      .map((MapEntry<ReportType, String> e) =>
                          DropdownMenuItem<ReportType>(value: e.key, child: Text(e.value)))
                      .toList(growable: false),
                  onChanged: (ReportType? value) {
                    if (value == null) return;
                    setState(() {
                      _type = value;
                      _activeRequest = null;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                _ScopePicker(
                  type: _type,
                  start: _start,
                  end: _end,
                  dayPlanId: _dayPlanId,
                  goalId: _goalId,
                  requirementId: _requirementId,
                  cycleGroupId: _cycleGroupId,
                  onStartChanged: (DateTime d) => setState(() => _start = d),
                  onEndChanged: (DateTime d) => setState(() => _end = d),
                  onDayPlanChanged: (String? id) => setState(() => _dayPlanId = id),
                  onGoalChanged: (String? id) => setState(() => _goalId = id),
                  onRequirementChanged: (String? id) => setState(() => _requirementId = id),
                  onCycleGroupChanged: (String? id) => setState(() => _cycleGroupId = id),
                ),
                const SizedBox(height: AppSpacing.md),
                SegmentedButton<ReportFormat>(
                  segments: const <ButtonSegment<ReportFormat>>[
                    ButtonSegment<ReportFormat>(value: ReportFormat.markdown, label: Text('Markdown')),
                    ButtonSegment<ReportFormat>(value: ReportFormat.pdf, label: Text('PDF')),
                  ],
                  selected: <ReportFormat>{_format},
                  onSelectionChanged: (Set<ReportFormat> selection) =>
                      setState(() => _format = selection.first),
                ),
                const SizedBox(height: AppSpacing.md),
                BasirahPrimaryButton(
                  label: 'Generate preview',
                  icon: Icons.description_outlined,
                  onPressed: _canGenerate ? _generate : null,
                ),
              ],
            ),
          ),
          if (_activeRequest != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            const Text('Preview', style: AppTypography.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            _ReportPreview(request: _activeRequest!, format: _format),
          ],
          const SizedBox(height: AppSpacing.lg),
          const Text('Recent exports', style: AppTypography.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          const _ReportHistoryList(),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class _ScopePicker extends ConsumerWidget {
  const _ScopePicker({
    required this.type,
    required this.start,
    required this.end,
    required this.dayPlanId,
    required this.goalId,
    required this.requirementId,
    required this.cycleGroupId,
    required this.onStartChanged,
    required this.onEndChanged,
    required this.onDayPlanChanged,
    required this.onGoalChanged,
    required this.onRequirementChanged,
    required this.onCycleGroupChanged,
  });

  final ReportType type;
  final DateTime start;
  final DateTime end;
  final String? dayPlanId;
  final String? goalId;
  final String? requirementId;
  final String? cycleGroupId;
  final ValueChanged<DateTime> onStartChanged;
  final ValueChanged<DateTime> onEndChanged;
  final ValueChanged<String?> onDayPlanChanged;
  final ValueChanged<String?> onGoalChanged;
  final ValueChanged<String?> onRequirementChanged;
  final ValueChanged<String?> onCycleGroupChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (type == ReportType.daily) {
      final AsyncValue<List<DayPlan>> dayPlansAsync = ref.watch(recentDayPlansForReportsProvider);
      return dayPlansAsync.when(
        loading: () => const LoadingView(),
        error: (Object e, StackTrace s) => Text('Error: $e'),
        data: (List<DayPlan> dayPlans) {
          if (dayPlans.isEmpty) {
            return const Text('No days planned yet.', style: AppTypography.subtitle);
          }
          return DropdownButtonFormField<String>(
            initialValue: dayPlanId,
            decoration: const InputDecoration(labelText: 'Day'),
            items: dayPlans
                .map((DayPlan d) => DropdownMenuItem<String>(
                      value: d.id,
                      child: Text(ReportFormatUtils.date(d.localDate)),
                    ))
                .toList(growable: false),
            onChanged: onDayPlanChanged,
          );
        },
      );
    }

    if (_dateRangeTypes.contains(type)) {
      return Row(
        children: <Widget>[
          Expanded(
            child: _DateField(
              label: 'From',
              value: start,
              onPick: onStartChanged,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _DateField(
              label: 'To (exclusive)',
              value: end,
              onPick: onEndChanged,
            ),
          ),
        ],
      );
    }

    if (type == ReportType.goal) {
      final AsyncValue<List<Goal>> goalsAsync = ref.watch(allGoalsProvider);
      return goalsAsync.when(
        loading: () => const LoadingView(),
        error: (Object e, StackTrace s) => Text('Error: $e'),
        data: (List<Goal> goals) {
          if (goals.isEmpty) {
            return const Text('No goals yet.', style: AppTypography.subtitle);
          }
          return DropdownButtonFormField<String>(
            initialValue: goalId,
            decoration: const InputDecoration(labelText: 'Goal'),
            items: goals
                .map((Goal g) => DropdownMenuItem<String>(value: g.id, child: Text(g.title)))
                .toList(growable: false),
            onChanged: onGoalChanged,
          );
        },
      );
    }

    if (type == ReportType.requirement) {
      final AsyncValue<List<Requirement>> requirementsAsync = ref.watch(allRequirementsProvider);
      return requirementsAsync.when(
        loading: () => const LoadingView(),
        error: (Object e, StackTrace s) => Text('Error: $e'),
        data: (List<Requirement> requirements) {
          if (requirements.isEmpty) {
            return const Text('No requirements yet.', style: AppTypography.subtitle);
          }
          return DropdownButtonFormField<String>(
            initialValue: requirementId,
            decoration: const InputDecoration(labelText: 'Requirement'),
            items: requirements
                .map((Requirement r) => DropdownMenuItem<String>(value: r.id, child: Text(r.title)))
                .toList(growable: false),
            onChanged: onRequirementChanged,
          );
        },
      );
    }

    if (type == ReportType.cycleGroup) {
      final AsyncValue<List<CycleGroup>> groupsAsync = ref.watch(activeCycleGroupsProvider);
      return groupsAsync.when(
        loading: () => const LoadingView(),
        error: (Object e, StackTrace s) => Text('Error: $e'),
        data: (List<CycleGroup> groups) {
          if (groups.isEmpty) {
            return const Text('No cycle groups yet.', style: AppTypography.subtitle);
          }
          return DropdownButtonFormField<String>(
            initialValue: cycleGroupId,
            decoration: const InputDecoration(labelText: 'Cycle group'),
            items: groups
                .map((CycleGroup g) => DropdownMenuItem<String>(value: g.id, child: Text(g.name)))
                .toList(growable: false),
            onChanged: onCycleGroupChanged,
          );
        },
      );
    }

    return const SizedBox.shrink();
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.value, required this.onPick});

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          onPick(picked);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(ReportFormatUtils.date(value)),
      ),
    );
  }
}

class _ReportPreview extends ConsumerWidget {
  const _ReportPreview({required this.request, required this.format});

  final ReportRequest request;
  final ReportFormat format;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ReportDocument> documentAsync = ref.watch(reportDocumentProvider(request));

    return documentAsync.when(
      loading: () => const BasirahCard(child: LoadingView()),
      error: (Object error, StackTrace stackTrace) => BasirahCard(child: Text('Could not build report: $error')),
      data: (ReportDocument document) {
        final String markdown = ref.watch(markdownReportRendererProvider).render(document);
        return BasirahCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(document.title, style: AppTypography.titleMedium),
              if (document.subtitle != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(document.subtitle!, style: AppTypography.subtitle),
              ],
              const SizedBox(height: AppSpacing.md),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 500),
                child: SingleChildScrollView(
                  child: SelectableText(markdown, style: AppTypography.bodyMedium),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Expanded(
                    child: BasirahPrimaryButton(
                      label: 'Export / Share Report',
                      icon: Icons.ios_share_outlined,
                      onPressed: () => _export(context, ref, document),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref, ReportDocument document) async {
    final String? warningEnabled =
        await ref.read(appSettingsDaoProvider).getValue(AppSettingsKeys.exportWarningEnabled);
    if (warningEnabled != 'false') {
      if (!context.mounted) {
        return;
      }
      final bool confirmed = await ConfirmationSheet.show(
        context,
        title: 'Export report',
        message: 'This report can contain sensitive personal information (cravings, procrastination, '
            'and goal history). It will only be shared or saved where you choose next \u2014 '
            'Basirah never uploads it automatically.',
        confirmLabel: 'Continue',
      );
      if (!confirmed) {
        return;
      }
    }

    final String fileName = _fileNameFor(document);
    final ReportExportService exportService = ref.read(reportExportServiceProvider);

    if (format == ReportFormat.markdown) {
      final String markdown = ref.read(markdownReportRendererProvider).render(document);
      await exportService.shareMarkdown(markdown, fileName: fileName, subject: document.title);
    } else {
      final Uint8List bytes = await ref.read(pdfReportRendererProvider).render(document);
      await exportService.sharePdf(bytes, fileName: fileName);
    }

    await ref.read(reportsRepositoryProvider).recordReportExport(
          ReportRecord(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            reportType: request.reportType,
            format: format,
            title: document.title,
            dateRangeStart: request.start,
            dateRangeEnd: request.end,
            goalId: request.goalId,
            requirementId: request.requirementId,
            createdAt: DateTime.now(),
          ),
        );
  }

  String _fileNameFor(ReportDocument document) {
    final String sanitized = document.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    return 'basirah-$sanitized';
  }
}

class _ReportHistoryList extends ConsumerWidget {
  const _ReportHistoryList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ReportRecord>> historyAsync = ref.watch(reportHistoryProvider);

    return historyAsync.when(
      loading: () => const LoadingView(),
      error: (Object e, StackTrace s) => const SizedBox.shrink(),
      data: (List<ReportRecord> records) {
        if (records.isEmpty) {
          return const Text('No reports exported yet.', style: AppTypography.subtitle);
        }
        return BasirahCard(
          child: Column(
            children: records
                .map(
                  (ReportRecord record) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: <Widget>[
                        const Icon(Icons.description_outlined, color: AppColors.primary, size: 18),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text(record.title, style: AppTypography.bodyMedium)),
                        Text(ReportFormatUtils.date(record.createdAt), style: AppTypography.subtitle),
                      ],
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
