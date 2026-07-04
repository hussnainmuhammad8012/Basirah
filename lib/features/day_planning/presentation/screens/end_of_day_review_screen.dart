/// End-of-day review flow (plan section 7.6, "End-of-day flow").
///
/// The `day_plans` table has a single `reflectionDeltaJson` column, so the
/// three reflection questions ("what worked", "what failed", "the main
/// lesson") are combined into one formatted block on save; "what should be
/// avoided tomorrow" is stored separately in `tomorrowRiskDeltaJson` since
/// it has its own dedicated column and feeds the next-day reminder. See
/// docs/local/module_docs/day_planning.md.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/basirah_text_field.dart';
import '../../../../core/widgets/loading_view.dart';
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
  final Map<String, TextEditingController> _commitmentReasons = <String, TextEditingController>{};
  final Map<String, TextEditingController> _targetActualMinutes = <String, TextEditingController>{};
  final Map<String, TextEditingController> _targetQuality = <String, TextEditingController>{};
  final Map<String, TextEditingController> _targetNotes = <String, TextEditingController>{};

  final TextEditingController _whatWorkedController = TextEditingController();
  final TextEditingController _whatFailedController = TextEditingController();
  final TextEditingController _mainLessonController = TextEditingController();
  final TextEditingController _avoidTomorrowController = TextEditingController();

  bool _initialized = false;
  bool _submitting = false;

  @override
  void dispose() {
    for (final TextEditingController c in _commitmentReasons.values) {
      c.dispose();
    }
    for (final TextEditingController c in _targetActualMinutes.values) {
      c.dispose();
    }
    for (final TextEditingController c in _targetQuality.values) {
      c.dispose();
    }
    for (final TextEditingController c in _targetNotes.values) {
      c.dispose();
    }
    _whatWorkedController.dispose();
    _whatFailedController.dispose();
    _mainLessonController.dispose();
    _avoidTomorrowController.dispose();
    super.dispose();
  }

  void _ensureInitialized(List<DayCommitment> commitments, List<DayTarget> targets) {
    if (_initialized) {
      return;
    }
    _initialized = true;
    for (final DayCommitment c in commitments) {
      _commitmentStatuses[c.id] = c.status;
      _commitmentReasons[c.id] = TextEditingController(text: c.resultNote ?? '');
    }
    for (final DayTarget t in targets) {
      _targetActualMinutes[t.id] =
          TextEditingController(text: (t.actualMinutes ?? 0).toString());
      _targetQuality[t.id] = TextEditingController(text: t.qualityRating?.toString() ?? '');
      _targetNotes[t.id] = TextEditingController(text: t.note ?? '');
    }
  }

  Future<void> _submit(DayPlan dayPlan, List<DayCommitment> commitments, List<DayTarget> targets) async {
    setState(() => _submitting = true);

    for (final DayCommitment c in commitments) {
      await ref.read(updateDayCommitmentUseCaseProvider)(
        c,
        status: _commitmentStatuses[c.id],
        resultNote: _commitmentReasons[c.id]?.text.trim().isEmpty ?? true
            ? null
            : _commitmentReasons[c.id]!.text.trim(),
      );
    }

    for (final DayTarget t in targets) {
      await ref.read(updateDayTargetUseCaseProvider)(
        t,
        actualMinutes: int.tryParse(_targetActualMinutes[t.id]?.text.trim() ?? ''),
        qualityRating: int.tryParse(_targetQuality[t.id]?.text.trim() ?? ''),
        note: _targetNotes[t.id]?.text.trim().isEmpty ?? true ? null : _targetNotes[t.id]!.text.trim(),
        status: DayTargetStatus.done,
      );
    }

    final StringBuffer reflection = StringBuffer();
    if (_whatWorkedController.text.trim().isNotEmpty) {
      reflection.writeln('What worked: ${_whatWorkedController.text.trim()}');
    }
    if (_whatFailedController.text.trim().isNotEmpty) {
      reflection.writeln('What failed: ${_whatFailedController.text.trim()}');
    }
    if (_mainLessonController.text.trim().isNotEmpty) {
      reflection.writeln('Main lesson: ${_mainLessonController.text.trim()}');
    }

    final result = await ref.read(completeEndOfDayUseCaseProvider)(
      dayPlan,
      reflection: reflection.toString().trim().isEmpty ? null : reflection.toString().trim(),
      tomorrowRisk: _avoidTomorrowController.text.trim().isEmpty
          ? null
          : _avoidTomorrowController.text.trim(),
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
                  _ensureInitialized(commitments, targets);

                  return ListView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: <Widget>[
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
                                  BasirahTextField(
                                    label: 'Progress note',
                                    controller: _targetNotes[t.id],
                                    maxLines: 2,
                                  ),
                                ],
                              ),
                            ),
                          )),
                      const SizedBox(height: AppSpacing.lg),
                      const Text('Reflection', style: AppTypography.titleLarge),
                      const SizedBox(height: AppSpacing.sm),
                      BasirahTextField(label: 'What worked?', controller: _whatWorkedController, maxLines: 2),
                      const SizedBox(height: AppSpacing.sm),
                      BasirahTextField(label: 'What failed?', controller: _whatFailedController, maxLines: 2),
                      const SizedBox(height: AppSpacing.sm),
                      BasirahTextField(
                        label: 'What should be avoided tomorrow?',
                        controller: _avoidTomorrowController,
                        maxLines: 2,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      BasirahTextField(
                        label: 'What is the main lesson?',
                        controller: _mainLessonController,
                        maxLines: 2,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      BasirahPrimaryButton(
                        label: 'Finish day',
                        isLoading: _submitting,
                        onPressed: () => _submit(dayPlan, commitments, targets),
                      ),
                    ],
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
  final TextEditingController reasonController;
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
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: CommitmentStatus.values
                  .map((CommitmentStatus s) => ChoiceChip(
                        label: Text(_label(s)),
                        selected: status == s,
                        onSelected: (_) => onStatusChanged(s),
                      ))
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.sm),
            BasirahTextField(label: 'Reason / note (optional)', controller: reasonController),
          ],
        ),
      ),
    );
  }

  String _label(CommitmentStatus status) => switch (status) {
        CommitmentStatus.pending => 'Pending',
        CommitmentStatus.done => 'Done',
        CommitmentStatus.partial => 'Partial',
        CommitmentStatus.missed => 'Missed',
      };
}
