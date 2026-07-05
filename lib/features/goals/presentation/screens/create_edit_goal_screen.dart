/// Create/edit goal form (plan section 7.4).
///
/// Kept as a single scrollable form for now; if it grows, it should be
/// split into steps per the plan's "Forms" guidance (section 11.4).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_quill/flutter_quill.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../../../core/widgets/basirah_text_field.dart';
import '../../../../core/widgets/basirah_rich_text_editor.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/widgets/confirmation_sheet.dart';
import '../../../rich_notes/presentation/widgets/attachment_picker.dart';
import '../../domain/entities/goal.dart';
import '../controllers/goals_providers.dart';

class CreateEditGoalScreen extends ConsumerStatefulWidget {
  const CreateEditGoalScreen({super.key, this.goalId});

  final String? goalId;

  bool get isEditing => goalId != null;

  @override
  ConsumerState<CreateEditGoalScreen> createState() => _CreateEditGoalScreenState();
}

class _CreateEditGoalScreenState extends ConsumerState<CreateEditGoalScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  late QuillController _descriptionController;
  late QuillController _whyController;
  late QuillController _fulfillmentController;
  final TextEditingController _minHoursController = TextEditingController();

  DateTime? _expectedStartAt;
  DateTime? _expectedEndAt;
  MinimumHoursPeriod? _minimumHoursPeriod;
  GoalProgressStrategy _progressStrategy = GoalProgressStrategy.basedOnRequirements;
  GoalStatus _status = GoalStatus.active;

  Goal? _existingGoal;
  bool _initialized = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _descriptionController = QuillController.basic();
    _whyController = QuillController.basic();
    _fulfillmentController = QuillController.basic();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _whyController.dispose();
    _fulfillmentController.dispose();
    _minHoursController.dispose();
    super.dispose();
  }

  void _populateFromGoal(Goal goal) {
    _existingGoal = goal;
    _titleController.text = goal.title;
    
    // Dispose previous basic controllers before creating new ones from JSON
    _descriptionController.dispose();
    _descriptionController = BasirahRichTextEditor.createController(goal.description);
    
    _whyController.dispose();
    _whyController = BasirahRichTextEditor.createController(goal.why);
    
    _fulfillmentController.dispose();
    _fulfillmentController = BasirahRichTextEditor.createController(goal.fulfillmentPlan);
    
    _minHoursController.text = goal.minimumHoursValue?.toString() ?? '';
    _expectedStartAt = goal.expectedStartAt;
    _expectedEndAt = goal.expectedEndAt;
    _minimumHoursPeriod = goal.minimumHoursPeriod;
    _progressStrategy = goal.progressStrategy;
    _status = goal.status;
  }

  Future<void> _pickDate({required bool isStart}) async {
    final DateTime initial = (isStart ? _expectedStartAt : _expectedEndAt) ?? DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) {
      return;
    }
    setState(() {
      if (isStart) {
        _expectedStartAt = picked;
      } else {
        _expectedEndAt = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _submitting = true);

    final double? minHours = double.tryParse(_minHoursController.text.trim());
    final String? descriptionJson = BasirahRichTextEditor.encodeController(_descriptionController);
    final String? whyJson = BasirahRichTextEditor.encodeController(_whyController);
    final String? fulfillmentJson = BasirahRichTextEditor.encodeController(_fulfillmentController);

    if (widget.isEditing && _existingGoal != null) {
      final Goal updated = _existingGoal!.copyWith(
        title: _titleController.text,
        description: descriptionJson,
        why: whyJson,
        fulfillmentPlan: fulfillmentJson,
        expectedStartAt: _expectedStartAt,
        expectedEndAt: _expectedEndAt,
        minimumHoursValue: minHours,
        minimumHoursPeriod: _minimumHoursPeriod,
        progressStrategy: _progressStrategy,
        status: _status,
      );
      final Result<Goal> result = await ref.read(updateGoalUseCaseProvider)(updated);
      _handleResult(result);
    } else {
      final Result<Goal> result = await ref.read(createGoalUseCaseProvider)(
        title: _titleController.text,
        description: descriptionJson,
        why: whyJson,
        fulfillmentPlan: fulfillmentJson,
        expectedStartAt: _expectedStartAt,
        expectedEndAt: _expectedEndAt,
        minimumHoursValue: minHours,
        minimumHoursPeriod: _minimumHoursPeriod,
        progressStrategy: _progressStrategy,
        status: _status,
      );
      _handleResult(result, isCreate: true);
    }
  }

  void _handleResult(Result<Goal> result, {bool isCreate = false}) {
    if (!mounted) {
      return;
    }
    setState(() => _submitting = false);
    result.when(
      success: (Goal goal) {
        if (isCreate) {
          context.pushReplacement(RouteNames.goalDetailPath(goal.id));
        } else {
          context.pop();
        }
      },
      failure: (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message)),
        );
      },
    );
  }

  Future<void> _confirmDelete() async {
    if (_existingGoal == null) {
      return;
    }
    final bool confirmed = await ConfirmationSheet.show(
      context,
      title: 'Delete this goal?',
      message: 'The goal will be removed from your lists. Related history is kept.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) {
      return;
    }
    await ref.read(deleteGoalUseCaseProvider)(_existingGoal!.id);
    if (mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isEditing && !_initialized) {
      final AsyncValue<Goal?> goalAsync = ref.watch(goalByIdProvider(widget.goalId!));
      goalAsync.whenData((Goal? goal) {
        if (goal != null && !_initialized) {
          _initialized = true;
          _populateFromGoal(goal);
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit goal' : 'New goal'),
        actions: <Widget>[
          if (widget.isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete goal',
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            BasirahTextField(
              label: 'Title',
              controller: _titleController,
              validator: (String? value) =>
                  (value == null || value.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahRichTextEditor(
              label: 'What is this goal?',
              controller: _descriptionController,
              placeholder: 'Add description...',
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahRichTextEditor(
              label: 'Why this goal was set',
              controller: _whyController,
              placeholder: 'Why are you setting this goal?',
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahRichTextEditor(
              label: 'How it will be fulfilled',
              controller: _fulfillmentController,
              placeholder: 'What is the action plan?',
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today_outlined, size: 16),
                    label: Text(_expectedStartAt == null
                        ? 'Start date'
                        : DateTimeUtils.formatDate(_expectedStartAt!)),
                    onPressed: () => _pickDate(isStart: true),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.event_outlined, size: 16),
                    label: Text(_expectedEndAt == null
                        ? 'End date'
                        : DateTimeUtils.formatDate(_expectedEndAt!)),
                    onPressed: () => _pickDate(isStart: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: BasirahTextField(
                    label: 'Minimum hours',
                    controller: _minHoursController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: DropdownButtonFormField<MinimumHoursPeriod>(
                    initialValue: _minimumHoursPeriod,
                    decoration: const InputDecoration(labelText: 'Per'),
                    items: MinimumHoursPeriod.values
                        .map((MinimumHoursPeriod p) => DropdownMenuItem<MinimumHoursPeriod>(
                              value: p,
                              child: Text(switch (p) {
                                MinimumHoursPeriod.perDay => 'Day',
                                MinimumHoursPeriod.perWeek => 'Week',
                                MinimumHoursPeriod.total => 'Total',
                              }),
                            ))
                        .toList(),
                    onChanged: (MinimumHoursPeriod? value) =>
                        setState(() => _minimumHoursPeriod = value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<GoalProgressStrategy>(
              initialValue: _progressStrategy,
              decoration: const InputDecoration(labelText: 'Progress strategy'),
              items: GoalProgressStrategy.values
                  .map((GoalProgressStrategy s) => DropdownMenuItem<GoalProgressStrategy>(
                        value: s,
                        child: Text(switch (s) {
                          GoalProgressStrategy.manual => 'Manual',
                          GoalProgressStrategy.basedOnRequirements => 'Based on requirements',
                          GoalProgressStrategy.basedOnWorkedHours => 'Based on worked hours',
                        }),
                      ))
                  .toList(),
              onChanged: (GoalProgressStrategy? value) {
                if (value != null) {
                  setState(() => _progressStrategy = value);
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<GoalStatus>(
              value: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: GoalStatus.values
                  .map((GoalStatus s) => DropdownMenuItem<GoalStatus>(
                        value: s,
                        child: Text(switch (s) {
                          GoalStatus.draft => 'Draft',
                          GoalStatus.active => 'Active',
                          GoalStatus.paused => 'Paused',
                          GoalStatus.completed => 'Completed',
                          GoalStatus.failed => 'Failed',
                          GoalStatus.abandoned => 'Abandoned',
                        }),
                      ))
                  .toList(),
              onChanged: (GoalStatus? value) {
                if (value != null) {
                  setState(() => _status = value);
                }
              },
            ),
            if (widget.isEditing) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              AttachmentPicker(ownerType: 'goal', ownerId: widget.goalId!),
            ],
            const SizedBox(height: AppSpacing.xl),
            BasirahPrimaryButton(
              label: widget.isEditing ? 'Save changes' : 'Create goal',
              isLoading: _submitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
