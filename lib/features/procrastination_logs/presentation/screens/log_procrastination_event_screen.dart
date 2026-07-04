/// Add/edit procrastination event form (plan section 7.9, "Procrastination
/// event fields"). Reachable from the catalog, a cycle detail screen, or
/// straight from the post-timer flow.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/domain/urge_enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../../../core/widgets/basirah_text_field.dart';
import '../../../goals/domain/entities/goal.dart';
import '../../../goals/presentation/controllers/goals_providers.dart';
import '../../../requirements/domain/entities/requirement.dart';
import '../../../requirements/presentation/controllers/requirements_providers.dart';
import '../../../urge_timer/presentation/controllers/urge_timer_controller.dart';
import '../../domain/entities/procrastination_catalog_item.dart';
import '../../domain/entities/procrastination_event.dart';
import '../../domain/usecases/log_procrastination_event_usecase.dart';
import '../controllers/procrastination_logs_providers.dart';

class LogProcrastinationEventScreen extends ConsumerStatefulWidget {
  const LogProcrastinationEventScreen({
    super.key,
    this.catalogId,
    this.cycleId,
    this.goalId,
    this.requirementId,
    this.timerSessionId,
  });

  final String? catalogId;
  final String? cycleId;
  final String? goalId;
  final String? requirementId;
  final String? timerSessionId;

  @override
  ConsumerState<LogProcrastinationEventScreen> createState() =>
      _LogProcrastinationEventScreenState();
}

class _LogProcrastinationEventScreenState extends ConsumerState<LogProcrastinationEventScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _requirementPartController = TextEditingController();
  final TextEditingController _whyController = TextEditingController();
  final TextEditingController _emotionalStateController = TextEditingController();
  final TextEditingController _whatFixedItController = TextEditingController();
  final TextEditingController _howReturnedController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  String? _selectedCatalogId;
  bool _attachToCycle = true;
  int _difficulty = 5;
  int _clarity = 5;
  int _energy = 5;
  ProcrastinationOutcome _outcome = ProcrastinationOutcome.unresolved;
  String? _goalId;
  String? _requirementId;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _selectedCatalogId = widget.catalogId;
    _goalId = widget.goalId;
    _requirementId = widget.requirementId;
  }

  @override
  void dispose() {
    _durationController.dispose();
    _requirementPartController.dispose();
    _whyController.dispose();
    _emotionalStateController.dispose();
    _whatFixedItController.dispose();
    _howReturnedController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String? _textOrNull(String value) => value.trim().isEmpty ? null : value.trim();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _submitting = true);

    final LogProcrastinationEventUseCase useCase = ref.read(logProcrastinationEventUseCaseProvider);
    final ProcrastinationEvent event = await useCase(
      LogProcrastinationEventInput(
        catalogId: _selectedCatalogId,
        attachToCycle: _attachToCycle,
        explicitCycleId: widget.cycleId,
        goalId: _goalId,
        requirementId: _requirementId,
        durationMinutes: int.tryParse(_durationController.text.trim()),
        requirementPart: _textOrNull(_requirementPartController.text),
        whyThisPartCausedDelay: _textOrNull(_whyController.text),
        emotionalState: _textOrNull(_emotionalStateController.text),
        difficultyRating: _difficulty,
        clarityRating: _clarity,
        energyRating: _energy,
        whatFixedIt: _textOrNull(_whatFixedItController.text),
        howReturned: _textOrNull(_howReturnedController.text),
        outcome: _outcome,
        note: _textOrNull(_noteController.text),
        endedAt: DateTime.now().toUtc(),
      ),
    );

    if (widget.timerSessionId != null) {
      await ref.read(urgeTimerControllerProvider.notifier).attachProcrastinationLink(
            cycleId: event.procrastinationCycleId,
            eventId: event.id,
          );
    }

    if (!mounted) {
      return;
    }
    setState(() => _submitting = false);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<ProcrastinationCatalogItem>> catalogAsync =
        ref.watch(activeProcrastinationCatalogProvider);
    final AsyncValue<List<Goal>> goalsAsync = ref.watch(allGoalsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Log procrastination')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            catalogAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (Object e, StackTrace s) => Text('Error: $e'),
              data: (List<ProcrastinationCatalogItem> items) {
                return DropdownButtonFormField<String?>(
                  initialValue: _selectedCatalogId,
                  decoration: const InputDecoration(labelText: 'Procrastination type'),
                  items: <DropdownMenuItem<String?>>[
                    const DropdownMenuItem<String?>(value: null, child: Text('Not sure / other')),
                    ...items.map(
                      (ProcrastinationCatalogItem item) =>
                          DropdownMenuItem<String?>(value: item.id, child: Text(item.name)),
                    ),
                  ],
                  onChanged: (String? value) => setState(() => _selectedCatalogId = value),
                );
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _attachToCycle,
              title: const Text('Group with the current avoidance cycle'),
              onChanged: (bool? value) => setState(() => _attachToCycle = value ?? true),
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(
              label: 'Which part of the requirement caused delay',
              controller: _requirementPartController,
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(
              label: 'Why that part caused procrastination',
              controller: _whyController,
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(label: 'Emotional state', controller: _emotionalStateController),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(
              label: 'Duration (minutes)',
              controller: _durationController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Difficulty: $_difficulty / 10'),
            Slider(
              value: _difficulty.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              label: '$_difficulty',
              onChanged: (double value) => setState(() => _difficulty = value.round()),
            ),
            Text('Clarity: $_clarity / 10'),
            Slider(
              value: _clarity.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              label: '$_clarity',
              onChanged: (double value) => setState(() => _clarity = value.round()),
            ),
            Text('Energy: $_energy / 10'),
            Slider(
              value: _energy.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              label: '$_energy',
              onChanged: (double value) => setState(() => _energy = value.round()),
            ),
            const SizedBox(height: AppSpacing.sm),
            BasirahTextField(label: 'What finally fixed it', controller: _whatFixedItController, maxLines: 2),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(label: 'How you came back', controller: _howReturnedController, maxLines: 2),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<ProcrastinationOutcome>(
              initialValue: _outcome,
              decoration: const InputDecoration(labelText: 'Outcome'),
              items: ProcrastinationOutcome.values
                  .map((ProcrastinationOutcome o) =>
                      DropdownMenuItem<ProcrastinationOutcome>(value: o, child: Text(o.name)))
                  .toList(),
              onChanged: (ProcrastinationOutcome? value) => setState(() => _outcome = value ?? _outcome),
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(label: 'Notes', controller: _noteController, maxLines: 3),
            const SizedBox(height: AppSpacing.md),
            goalsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (Object e, StackTrace s) => const SizedBox.shrink(),
              data: (List<Goal> goals) {
                return DropdownButtonFormField<String?>(
                  initialValue: _goalId,
                  decoration: const InputDecoration(labelText: 'Linked goal'),
                  items: <DropdownMenuItem<String?>>[
                    const DropdownMenuItem<String?>(value: null, child: Text('None')),
                    ...goals.map(
                      (Goal g) => DropdownMenuItem<String?>(value: g.id, child: Text(g.title)),
                    ),
                  ],
                  onChanged: (String? value) => setState(() {
                    _goalId = value;
                    _requirementId = null;
                  }),
                );
              },
            ),
            if (_goalId != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Consumer(
                builder: (BuildContext context, WidgetRef ref, _) {
                  final AsyncValue<List<Requirement>> requirementsAsync =
                      ref.watch(requirementsForGoalProvider(_goalId!));
                  return requirementsAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (Object e, StackTrace s) => const SizedBox.shrink(),
                    data: (List<Requirement> requirements) {
                      return DropdownButtonFormField<String?>(
                        initialValue: _requirementId,
                        decoration: const InputDecoration(labelText: 'Linked requirement'),
                        items: <DropdownMenuItem<String?>>[
                          const DropdownMenuItem<String?>(value: null, child: Text('None')),
                          ...requirements.map(
                            (Requirement r) =>
                                DropdownMenuItem<String?>(value: r.id, child: Text(r.title)),
                          ),
                        ],
                        onChanged: (String? value) => setState(() => _requirementId = value),
                      );
                    },
                  );
                },
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            BasirahPrimaryButton(label: 'Save', isLoading: _submitting, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
