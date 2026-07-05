/// Add/edit craving event form (plan section 7.8, "Add/edit craving
/// event"). Reachable from the craving catalog, a cycle detail screen, or
/// straight from the post-timer flow (query params pre-fill intensity and
/// outcome, and the saved event is linked back to the timer session).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../../../core/domain/urge_enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../../../core/widgets/basirah_text_field.dart';
import '../../../../core/widgets/basirah_rich_text_editor.dart';
import '../../../rich_notes/presentation/widgets/attachment_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../goals/domain/entities/goal.dart';
import '../../../goals/presentation/controllers/goals_providers.dart';
import '../../../requirements/domain/entities/requirement.dart';
import '../../../requirements/presentation/controllers/requirements_providers.dart';
import '../../../urge_timer/presentation/controllers/urge_timer_controller.dart';
import '../../domain/entities/craving_catalog_item.dart';
import '../../domain/entities/craving_event.dart';
import '../../domain/usecases/log_craving_event_usecase.dart';
import '../controllers/craving_logs_providers.dart';

class LogCravingEventScreen extends ConsumerStatefulWidget {
  const LogCravingEventScreen({
    super.key,
    this.catalogId,
    this.cycleId,
    this.timerSessionId,
    this.initialIntensity,
    this.initialOutcome,
  });

  final String? catalogId;
  final String? cycleId;
  final String? timerSessionId;
  final int? initialIntensity;
  final String? initialOutcome;

  @override
  ConsumerState<LogCravingEventScreen> createState() => _LogCravingEventScreenState();
}

class _LogCravingEventScreenState extends ConsumerState<LogCravingEventScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _freeTextNameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  late QuillController _environmentController;
  final TextEditingController _peopleController = TextEditingController();
  late QuillController _triggerController;
  late QuillController _whatHappenedController;
  late QuillController _experienceController;
  late QuillController _whatHelpedController;
  late QuillController _whatMadeWorseController;

  late final String _eventId;
  String? _selectedCatalogId;
  bool _attachToCycle = true;
  CauseType _causeType = CauseType.unknown;
  TemperatureType _temperatureType = TemperatureType.unknown;
  UrgeOutcome _outcome = UrgeOutcome.unknown;
  int _intensity = 5;
  String? _goalId;
  String? _requirementId;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _eventId = const Uuid().v4();
    _selectedCatalogId = widget.catalogId;
    _intensity = widget.initialIntensity ?? 5;
    _outcome = _parseOutcome(widget.initialOutcome);
    _whatHappenedController = QuillController.basic();
    _experienceController = QuillController.basic();
    _whatHelpedController = QuillController.basic();
    _whatMadeWorseController = QuillController.basic();
    _environmentController = QuillController.basic();
    _triggerController = QuillController.basic();
  }

  UrgeOutcome _parseOutcome(String? raw) {
    switch (raw) {
      case 'survived':
        return UrgeOutcome.survived;
      case 'failed':
        return UrgeOutcome.failed;
      case 'grey':
        return UrgeOutcome.grey;
      default:
        return UrgeOutcome.unknown;
    }
  }

  @override
  void dispose() {
    _freeTextNameController.dispose();
    _locationController.dispose();
    _environmentController.dispose();
    _peopleController.dispose();
    _triggerController.dispose();
    _whatHappenedController.dispose();
    _experienceController.dispose();
    _whatHelpedController.dispose();
    _whatMadeWorseController.dispose();
    super.dispose();
  }

  String? _textOrNull(String value) => value.trim().isEmpty ? null : value.trim();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _submitting = true);

    final LogCravingEventUseCase useCase = ref.read(logCravingEventUseCaseProvider);
    final String? whatHappenedJson = BasirahRichTextEditor.encodeController(_whatHappenedController);
    final String? experienceJson = BasirahRichTextEditor.encodeController(_experienceController);
    final String? whatHelpedJson = BasirahRichTextEditor.encodeController(_whatHelpedController);
    final String? whatMadeWorseJson = BasirahRichTextEditor.encodeController(_whatMadeWorseController);

    final String? environmentJson = BasirahRichTextEditor.encodeController(_environmentController);
    final String? triggerJson = BasirahRichTextEditor.encodeController(_triggerController);

    final CravingEvent event = await useCase(
      LogCravingEventInput(
        id: _eventId,
        catalogId: _selectedCatalogId,
        freeTextName: _selectedCatalogId == null ? _textOrNull(_freeTextNameController.text) : null,
        attachToCycle: _attachToCycle,
        explicitCycleId: widget.cycleId,
        goalId: _goalId,
        requirementId: _requirementId,
        causeType: _causeType,
        locationText: _textOrNull(_locationController.text),
        environment: environmentJson,
        peopleAroundCount: int.tryParse(_peopleController.text.trim()),
        temperatureType: _temperatureType,
        trigger: triggerJson,
        intensityRating: _intensity,
        outcome: _outcome,
        whatHappened: whatHappenedJson,
        experience: experienceJson,
        whatHelped: whatHelpedJson,
        whatMadeWorse: whatMadeWorseJson,
      ),
    );

    if (widget.timerSessionId != null) {
      await ref.read(urgeTimerControllerProvider.notifier).attachCravingLink(
            cycleId: event.cravingCycleId,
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
    final AsyncValue<List<CravingCatalogItem>> catalogAsync = ref.watch(activeCravingCatalogProvider);
    final AsyncValue<List<Goal>> goalsAsync = ref.watch(allGoalsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Log a craving')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            catalogAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (Object e, StackTrace s) => Text('Error: $e'),
              data: (List<CravingCatalogItem> items) {
                return DropdownButtonFormField<String?>(
                  initialValue: _selectedCatalogId,
                  decoration: const InputDecoration(labelText: 'Craving'),
                  items: <DropdownMenuItem<String?>>[
                    const DropdownMenuItem<String?>(value: null, child: Text('Other / describe below')),
                    ...items.map(
                      (CravingCatalogItem item) =>
                          DropdownMenuItem<String?>(value: item.id, child: Text(item.name)),
                    ),
                  ],
                  onChanged: (String? value) => setState(() => _selectedCatalogId = value),
                );
              },
            ),
            if (_selectedCatalogId == null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              BasirahTextField(label: 'Describe the craving', controller: _freeTextNameController),
            ] else ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _attachToCycle,
                title: const Text('Group with the current cycle for this craving'),
                onChanged: (bool? value) => setState(() => _attachToCycle = value ?? true),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<CauseType>(
              initialValue: _causeType,
              decoration: const InputDecoration(labelText: 'Cause'),
              items: CauseType.values
                  .map((CauseType c) => DropdownMenuItem<CauseType>(value: c, child: Text(c.name)))
                  .toList(),
              onChanged: (CauseType? value) => setState(() => _causeType = value ?? _causeType),
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(label: 'Location', controller: _locationController),
            const SizedBox(height: AppSpacing.md),
            BasirahRichTextEditor(
              label: 'Environment',
              controller: _environmentController,
              placeholder: 'Describe your surroundings...',
              maxHeight: 120,
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(
              label: 'People around (count)',
              controller: _peopleController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<TemperatureType>(
              initialValue: _temperatureType,
              decoration: const InputDecoration(labelText: 'Temperature'),
              items: TemperatureType.values
                  .map((TemperatureType t) =>
                      DropdownMenuItem<TemperatureType>(value: t, child: Text(t.name)))
                  .toList(),
              onChanged: (TemperatureType? value) =>
                  setState(() => _temperatureType = value ?? _temperatureType),
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahRichTextEditor(
              label: 'Trigger',
              controller: _triggerController,
              placeholder: 'What triggered this craving...',
              maxHeight: 120,
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Intensity: $_intensity / 10'),
            Slider(
              value: _intensity.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              label: '$_intensity',
              onChanged: (double value) => setState(() => _intensity = value.round()),
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<UrgeOutcome>(
              initialValue: _outcome,
              decoration: const InputDecoration(labelText: 'Outcome'),
              items: UrgeOutcome.values
                  .map((UrgeOutcome o) => DropdownMenuItem<UrgeOutcome>(value: o, child: Text(o.name)))
                  .toList(),
              onChanged: (UrgeOutcome? value) => setState(() => _outcome = value ?? _outcome),
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahRichTextEditor(
              label: 'What happened',
              controller: _whatHappenedController,
              placeholder: 'What happened?',
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahRichTextEditor(
              label: 'Experience',
              controller: _experienceController,
              placeholder: 'Describe the raw feelings...',
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahRichTextEditor(
              label: 'What helped',
              controller: _whatHelpedController,
              placeholder: 'What helped resist it?',
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahRichTextEditor(
              label: 'What made it worse',
              controller: _whatMadeWorseController,
              placeholder: 'What made the craving worse?',
            ),
            const SizedBox(height: AppSpacing.md),
            goalsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (Object e, StackTrace s) => const SizedBox.shrink(),
              data: (List<Goal> goals) {
                return DropdownButtonFormField<String?>(
                  initialValue: _goalId,
                  decoration: const InputDecoration(labelText: 'Linked goal (optional)'),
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
                        decoration: const InputDecoration(labelText: 'Linked requirement (optional)'),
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
            const SizedBox(height: AppSpacing.md),
            AttachmentPicker(ownerType: 'craving_event', ownerId: _eventId),
            const SizedBox(height: AppSpacing.xl),
            BasirahPrimaryButton(label: 'Save', isLoading: _submitting, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
