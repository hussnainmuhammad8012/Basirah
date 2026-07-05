/// Create/edit requirement form (plan section 7.5).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_quill/flutter_quill.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../../../core/widgets/basirah_text_field.dart';
import '../../../../core/widgets/basirah_rich_text_editor.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/widgets/confirmation_sheet.dart';
import '../../../rich_notes/presentation/widgets/attachment_picker.dart';
import '../../domain/entities/requirement.dart';
import '../controllers/requirements_providers.dart';

class CreateEditRequirementScreen extends ConsumerStatefulWidget {
  const CreateEditRequirementScreen({
    super.key,
    required this.goalId,
    this.parentRequirementId,
    this.requirementId,
  });

  final String goalId;
  final String? parentRequirementId;
  final String? requirementId;

  bool get isEditing => requirementId != null;

  @override
  ConsumerState<CreateEditRequirementScreen> createState() =>
      _CreateEditRequirementScreenState();
}

class _CreateEditRequirementScreenState extends ConsumerState<CreateEditRequirementScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  late QuillController _descriptionController;
  late QuillController _whyFitsController;
  final TextEditingController _importanceController = TextEditingController();

  DateTime? _expectedStartAt;
  DateTime? _expectedEndAt;
  RequirementStatus _status = RequirementStatus.notStarted;

  Requirement? _existing;
  bool _initialized = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _descriptionController = QuillController.basic();
    _whyFitsController = QuillController.basic();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _whyFitsController.dispose();
    _importanceController.dispose();
    super.dispose();
  }

  void _populate(Requirement requirement) {
    _existing = requirement;
    _titleController.text = requirement.title;
    
    _descriptionController.dispose();
    _descriptionController = BasirahRichTextEditor.createController(requirement.description);
    
    _whyFitsController.dispose();
    _whyFitsController = BasirahRichTextEditor.createController(requirement.whyFits);
    
    _importanceController.text = requirement.importanceRating?.toString() ?? '';
    _expectedStartAt = requirement.expectedStartAt;
    _expectedEndAt = requirement.expectedEndAt;
    _status = requirement.status;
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
    final int? importance = int.tryParse(_importanceController.text.trim());
    final String? descriptionJson = BasirahRichTextEditor.encodeController(_descriptionController);
    final String? whyFitsJson = BasirahRichTextEditor.encodeController(_whyFitsController);

    if (widget.isEditing && _existing != null) {
      final Requirement updated = _existing!.copyWith(
        title: _titleController.text,
        description: descriptionJson,
        whyFits: whyFitsJson,
        importanceRating: importance,
        expectedStartAt: _expectedStartAt,
        expectedEndAt: _expectedEndAt,
        status: _status,
      );
      final Result<Requirement> result =
          await ref.read(updateRequirementUseCaseProvider)(updated);
      _handleResult(result);
    } else {
      final Result<Requirement> result = await ref.read(createRequirementUseCaseProvider)(
        goalId: widget.goalId,
        parentRequirementId: widget.parentRequirementId,
        title: _titleController.text,
        description: descriptionJson,
        whyFits: whyFitsJson,
        importanceRating: importance,
        expectedStartAt: _expectedStartAt,
        expectedEndAt: _expectedEndAt,
      );
      _handleResult(result);
    }
  }

  void _handleResult(Result<Requirement> result) {
    if (!mounted) {
      return;
    }
    setState(() => _submitting = false);
    result.when(
      success: (Requirement requirement) => context.pop(),
      failure: (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message)),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    if (_existing == null) {
      return;
    }
    final bool confirmed = await ConfirmationSheet.show(
      context,
      title: 'Delete this requirement?',
      message: 'It will be removed from the tree. Related history is kept.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) {
      return;
    }
    await ref.read(deleteRequirementUseCaseProvider)(_existing!.id);
    if (mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isEditing && !_initialized) {
      final AsyncValue<Requirement?> requirementAsync =
          ref.watch(requirementByIdProvider(widget.requirementId!));
      requirementAsync.whenData((Requirement? requirement) {
        if (requirement != null && !_initialized) {
          _initialized = true;
          _populate(requirement);
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit requirement' : 'New requirement'),
        actions: <Widget>[
          if (widget.isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete requirement',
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
              label: 'Explanation',
              controller: _descriptionController,
              placeholder: 'Explain this requirement...',
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahRichTextEditor(
              label: 'Why this fits into the goal',
              controller: _whyFitsController,
              placeholder: 'Why does this fit the goal?',
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(
              label: 'Importance (1-10)',
              controller: _importanceController,
              keyboardType: TextInputType.number,
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return null;
                }
                final int? parsed = int.tryParse(value.trim());
                if (parsed == null || parsed < 1 || parsed > 10) {
                  return 'Enter a number from 1 to 10';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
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
                        ? 'Due date'
                        : DateTimeUtils.formatDate(_expectedEndAt!)),
                    onPressed: () => _pickDate(isStart: false),
                  ),
                ),
              ],
            ),
            if (widget.isEditing) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<RequirementStatus>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: RequirementStatus.values
                    .map((RequirementStatus s) => DropdownMenuItem<RequirementStatus>(
                          value: s,
                          child: Text(switch (s) {
                            RequirementStatus.notStarted => 'Not started',
                            RequirementStatus.active => 'Active',
                            RequirementStatus.blocked => 'Blocked',
                            RequirementStatus.completed => 'Completed',
                            RequirementStatus.completedLate => 'Completed late',
                            RequirementStatus.skipped => 'Skipped',
                          }),
                        ))
                    .toList(),
                onChanged: (RequirementStatus? value) {
                  if (value != null) {
                    setState(() => _status = value);
                  }
                },
              ),
            ],
            if (widget.isEditing) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              AttachmentPicker(ownerType: 'requirement', ownerId: widget.requirementId!),
            ],
            const SizedBox(height: AppSpacing.xl),
            BasirahPrimaryButton(
              label: widget.isEditing ? 'Save changes' : 'Add requirement',
              isLoading: _submitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
