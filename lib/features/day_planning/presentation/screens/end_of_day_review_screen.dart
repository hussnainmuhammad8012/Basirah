/// End-of-day review flow (plan section 7.6, "End-of-day flow").
library;

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/basirah_rich_text_editor.dart';
import '../../../../core/widgets/basirah_text_field.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../day_to_day_tasks/domain/entities/day_to_day_task_assignment.dart';
import '../../../day_to_day_tasks/presentation/controllers/day_to_day_tasks_providers.dart';
import '../../../reports/domain/rendering/report_format_utils.dart';
import '../../domain/entities/day_commitment.dart';
import '../../domain/entities/day_plan.dart';
import '../../domain/entities/day_target.dart';
import '../controllers/day_planning_providers.dart';
import '../widgets/day_target_tile.dart';

class EndOfDayReviewScreen extends ConsumerStatefulWidget {
  const EndOfDayReviewScreen({super.key, required this.dayId});

  final String dayId;

  @override
  ConsumerState<EndOfDayReviewScreen> createState() => _EndOfDayReviewScreenState();
}

class _EndOfDayReviewScreenState extends ConsumerState<EndOfDayReviewScreen> {
  final Map<String, CommitmentStatus> _commitmentStatuses = <String, CommitmentStatus>{};
  final Map<String, QuillController> _commitmentReasons = <String, QuillController>{};
  final Map<String, TextEditingController> _targetActualMinutes = <String, TextEditingController>{};
  final Map<String, TextEditingController> _targetQuality = <String, TextEditingController>{};
  final Map<String, QuillController> _targetNotes = <String, QuillController>{};

  // Day-to-Day Tasks State
  final Map<String, DayToDayTaskStatus> _taskStatuses = <String, DayToDayTaskStatus>{};
  final Map<String, QuillController> _taskJustifications = <String, QuillController>{};

  // Summary Rich Text Editor State
  final QuillController _summaryController = QuillController.basic();

  late QuillController _whatWorkedController;
  late QuillController _whatFailedController;
  late QuillController _mainLessonController;
  late QuillController _avoidTomorrowController;

  bool _initialized = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _whatWorkedController = QuillController.basic();
    _whatFailedController = QuillController.basic();
    _mainLessonController = QuillController.basic();
    _avoidTomorrowController = QuillController.basic();
  }

  @override
  void dispose() {
    for (final QuillController c in _commitmentReasons.values) {
      c.dispose();
    }
    for (final TextEditingController c in _targetActualMinutes.values) {
      c.dispose();
    }
    for (final TextEditingController c in _targetQuality.values) {
      c.dispose();
    }
    for (final QuillController c in _targetNotes.values) {
      c.dispose();
    }
    for (final QuillController c in _taskJustifications.values) {
      c.dispose();
    }
    _summaryController.dispose();
    _whatWorkedController.dispose();
    _whatFailedController.dispose();
    _mainLessonController.dispose();
    _avoidTomorrowController.dispose();
    super.dispose();
  }

  void _ensureInitialized(
    DayPlan dayPlan,
    List<DayCommitment> commitments,
    List<DayTarget> targets,
    List<DayToDayTaskAssignment> taskAssignments,
  ) {
    if (_initialized) {
      return;
    }
    _initialized = true;
    for (final DayCommitment c in commitments) {
      _commitmentStatuses[c.id] = c.status;
      _commitmentReasons[c.id] = BasirahRichTextEditor.createController(c.resultNote);
    }
    for (final DayTarget t in targets) {
      _targetActualMinutes[t.id] =
          TextEditingController(text: (t.actualMinutes ?? 0).toString());
      _targetQuality[t.id] = TextEditingController(text: t.qualityRating?.toString() ?? '');
      _targetNotes[t.id] = BasirahRichTextEditor.createController(t.note);
    }
    for (final DayToDayTaskAssignment a in taskAssignments) {
      _taskStatuses[a.id] = a.status;
      _taskJustifications[a.id] = BasirahRichTextEditor.createController(a.justification);
    }
    if (dayPlan.summary != null && dayPlan.summary!.isNotEmpty) {
      try {
        final doc = Document.fromJson(jsonDecode(dayPlan.summary!));
        _summaryController.document = doc;
      } catch (_) {
        _summaryController.document = Document()..insert(0, dayPlan.summary!);
      }
    }
  }

  Future<void> _submit(
    DayPlan dayPlan,
    List<DayCommitment> commitments,
    List<DayTarget> targets,
    List<DayToDayTaskAssignment> taskAssignments,
  ) async {
    setState(() => _submitting = true);

    for (final DayCommitment c in commitments) {
      final String? reasonJson = BasirahRichTextEditor.encodeController(_commitmentReasons[c.id]!);
      await ref.read(updateDayCommitmentUseCaseProvider)(
        c,
        status: _commitmentStatuses[c.id],
        resultNote: reasonJson,
      );
    }

    for (final DayTarget t in targets) {
      final String? noteJson = BasirahRichTextEditor.encodeController(_targetNotes[t.id]!);
      await ref.read(updateDayTargetUseCaseProvider)(
        t,
        actualMinutes: int.tryParse(_targetActualMinutes[t.id]?.text.trim() ?? ''),
        qualityRating: int.tryParse(_targetQuality[t.id]?.text.trim() ?? ''),
        note: noteJson,
        status: DayTargetStatus.done,
      );
    }

    for (final DayToDayTaskAssignment a in taskAssignments) {
      final String? justificationJson = BasirahRichTextEditor.encodeController(_taskJustifications[a.id]!);
      await ref.read(updateDayToDayTaskAssignmentUseCaseProvider)(
        a,
        status: _taskStatuses[a.id] ?? a.status,
        justification: justificationJson,
      );
    }

    // Build reflection from rich text fields
    final StringBuffer reflection = StringBuffer();
    final String? whatWorkedJson = BasirahRichTextEditor.encodeController(_whatWorkedController);
    final String? whatFailedJson = BasirahRichTextEditor.encodeController(_whatFailedController);
    final String? mainLessonJson = BasirahRichTextEditor.encodeController(_mainLessonController);

    if (whatWorkedJson != null) {
      reflection.writeln('What worked: ${_whatWorkedController.document.toPlainText().trim()}');
    }
    if (whatFailedJson != null) {
      reflection.writeln('What failed: ${_whatFailedController.document.toPlainText().trim()}');
    }
    if (mainLessonJson != null) {
      reflection.writeln('Main lesson: ${_mainLessonController.document.toPlainText().trim()}');
    }

    final String? summaryEncoded = BasirahRichTextEditor.encodeController(_summaryController);
    final String? avoidTomorrowJson = BasirahRichTextEditor.encodeController(_avoidTomorrowController);

    final result = await ref.read(completeEndOfDayUseCaseProvider)(
      dayPlan,
      reflection: reflection.toString().trim().isEmpty ? null : reflection.toString().trim(),
      tomorrowRisk: avoidTomorrowJson,
      summary: summaryEncoded,
    );

    if (!mounted) {
      return;
    }
    setState(() => _submitting = false);

    result.when(
      success: (_) => context.go(RouteNames.home),
      failure: (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<DayPlan?> dayPlanAsync = ref.watch(dayPlanByIdProvider(widget.dayId));
    final AsyncValue<List<DayCommitment>> commitmentsAsync =
        ref.watch(commitmentsForDayProvider(widget.dayId));
    final AsyncValue<List<DayTarget>> targetsAsync = ref.watch(targetsForDayProvider(widget.dayId));
    final AsyncValue<List<DayToDayTaskAssignment>> taskAssignmentsAsync =
        ref.watch(dayToDayTaskAssignmentsProvider(widget.dayId));

    return Scaffold(
      appBar: AppBar(title: const Text('End-of-day review')),
      body: dayPlanAsync.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
        data: (DayPlan? dayPlan) {
          if (dayPlan == null) {
            return const Center(child: Text('This day plan was not found.'));
          }
          return commitmentsAsync.when(
            loading: () => const LoadingView(),
            error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
            data: (List<DayCommitment> commitments) {
              return targetsAsync.when(
                loading: () => const LoadingView(),
                error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
                data: (List<DayTarget> targets) {
                  return taskAssignmentsAsync.when(
                    loading: () => const LoadingView(),
                    error: (err, stack) => Center(child: Text('Error: $err')),
                    data: (List<DayToDayTaskAssignment> taskAssignments) {
                      _ensureInitialized(dayPlan, commitments, targets, taskAssignments);

                      return ListView(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        children: <Widget>[
                          const Text('Summary of the Day', style: AppTypography.headlineMedium),
                          const SizedBox(height: AppSpacing.sm),
                          BasirahRichTextEditor(
                            controller: _summaryController,
                            label: 'Summary',
                            placeholder: 'Where did your time go today? What patterns did you notice?',
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          if (commitments.isNotEmpty) ...<Widget>[
                            const Text('Commitments', style: AppTypography.titleLarge),
                            const SizedBox(height: AppSpacing.sm),
                            ...commitments.map((DayCommitment c) => _CommitmentReviewTile(
                                  commitment: c,
                                  status: _commitmentStatuses[c.id] ?? c.status,
                                  reasonController: _commitmentReasons[c.id]!,
                                  onStatusChanged: (CommitmentStatus status) =>
                                      setState(() => _commitmentStatuses[c.id] = status),
                                )),
                            const SizedBox(height: AppSpacing.lg),
                          ],
                          if (targets.isNotEmpty) ...<Widget>[
                            const Text('Targets', style: AppTypography.titleLarge),
                            const SizedBox(height: AppSpacing.sm),
                            ...targets.map((DayTarget t) => Padding(
                                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                                  child: BasirahCard(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        DayTargetTile(dayPlanId: widget.dayId, target: t),
                                        const SizedBox(height: AppSpacing.sm),
                                        BasirahTextField(
                                          label: 'Actual minutes',
                                          controller: _targetActualMinutes[t.id],
                                          keyboardType: TextInputType.number,
                                        ),
                                        const SizedBox(height: AppSpacing.sm),
                                        BasirahTextField(
                                          label: 'Quality (1-10)',
                                          controller: _targetQuality[t.id],
                                          keyboardType: TextInputType.number,
                                        ),
                                        const SizedBox(height: AppSpacing.sm),
                                        BasirahRichTextEditor(
                                          label: 'Progress note',
                                          controller: _targetNotes[t.id]!,
                                          placeholder: 'What progress did you make...',
                                          maxHeight: 120,
                                        ),
                                      ],
                                    ),
                                  ),
                                )),
                            const SizedBox(height: AppSpacing.lg),
                          ],
                          if (commitments.isNotEmpty || targets.isNotEmpty || taskAssignments.isNotEmpty) ...<Widget>[
                            const Text('Day-to-Day Tasks', style: AppTypography.titleLarge),
                            const SizedBox(height: AppSpacing.sm),
                            if (taskAssignments.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                                child: Text('No day-to-day habitual tasks selected for today.'),
                              ),
                            ...taskAssignments.map((DayToDayTaskAssignment a) => _TaskReviewTile(
                                  assignment: a,
                                  status: _taskStatuses[a.id] ?? a.status,
                                  justificationController: _taskJustifications[a.id]!,
                                  onStatusChanged: (DayToDayTaskStatus status) =>
                                      setState(() => _taskStatuses[a.id] = status),
                                )),
                            const SizedBox(height: AppSpacing.lg),
                          ],
                          const Text('Reflection', style: AppTypography.titleLarge),
                          const SizedBox(height: AppSpacing.sm),
                          BasirahRichTextEditor(
                            label: 'What worked?',
                            controller: _whatWorkedController,
                            placeholder: 'What strategies or approaches worked today...',
                            maxHeight: 120,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          BasirahRichTextEditor(
                            label: 'What failed?',
                            controller: _whatFailedController,
                            placeholder: 'What didn\'t go as planned...',
                            maxHeight: 120,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          BasirahRichTextEditor(
                            label: 'What should be avoided tomorrow?',
                            controller: _avoidTomorrowController,
                            placeholder: 'Risks or habits to watch out for...',
                            maxHeight: 120,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          BasirahRichTextEditor(
                            label: 'What is the main lesson?',
                            controller: _mainLessonController,
                            placeholder: 'The key takeaway from today...',
                            maxHeight: 120,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          BasirahPrimaryButton(
                            label: 'Finish day',
                            isLoading: _submitting,
                            onPressed: () => _submit(dayPlan, commitments, targets, taskAssignments),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _CommitmentReviewTile extends StatelessWidget {
  const _CommitmentReviewTile({
    required this.commitment,
    required this.status,
    required this.reasonController,
    required this.onStatusChanged,
  });

  final DayCommitment commitment;
  final CommitmentStatus status;
  final QuillController reasonController;
  final ValueChanged<CommitmentStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: BasirahCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(commitment.title, style: AppTypography.titleMedium),
            if (commitment.details != null) ...<Widget>[
              const SizedBox(height: 2),
              BasirahRichTextDisplay(jsonString: commitment.details),
            ],
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: CommitmentStatus.values.map((CommitmentStatus s) {
                final bool selected = s == status;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    label: Text(ReportFormatUtils.titleCaseFromCamel(s.name)),
                    selected: selected,
                    onSelected: (bool val) {
                      if (val) {
                        onStatusChanged(s);
                      }
                    },
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.sm),
            BasirahRichTextEditor(
              label: 'Result/reason note (optional)',
              controller: reasonController,
              placeholder: 'Why did this commitment succeed or fail...',
              maxHeight: 120,
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskReviewTile extends StatelessWidget {
  const _TaskReviewTile({
    required this.assignment,
    required this.status,
    required this.justificationController,
    required this.onStatusChanged,
  });

  final DayToDayTaskAssignment assignment;
  final DayToDayTaskStatus status;
  final QuillController justificationController;
  final ValueChanged<DayToDayTaskStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: BasirahCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(assignment.title, style: AppTypography.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: DayToDayTaskStatus.values.where((s) => s != DayToDayTaskStatus.pending).map((DayToDayTaskStatus s) {
                final bool selected = s == status;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    label: Text(ReportFormatUtils.titleCaseFromCamel(s.name)),
                    selected: selected,
                    onSelected: (bool val) {
                      if (val) {
                        onStatusChanged(s);
                      }
                    },
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.sm),
            BasirahRichTextEditor(
              label: 'Justification (optional)',
              controller: justificationController,
              placeholder: 'Why was this task done or skipped...',
              maxHeight: 120,
            ),
          ],
        ),
      ),
    );
  }
}
