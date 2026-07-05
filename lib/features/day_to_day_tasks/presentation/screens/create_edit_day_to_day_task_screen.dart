import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/result.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../../../core/widgets/basirah_rich_text_editor.dart';
import '../../../../core/widgets/basirah_text_field.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/entities/day_to_day_task.dart';
import '../controllers/day_to_day_tasks_providers.dart';

class CreateEditDayToDayTaskScreen extends ConsumerStatefulWidget {
  const CreateEditDayToDayTaskScreen({super.key, this.taskId});

  final String? taskId;

  @override
  ConsumerState<CreateEditDayToDayTaskScreen> createState() => _CreateEditDayToDayTaskScreenState();
}

class _CreateEditDayToDayTaskScreenState extends ConsumerState<CreateEditDayToDayTaskScreen> {
  final TextEditingController _titleController = TextEditingController();
  late QuillController _descriptionController;
  late QuillController _whyController;

  DayToDayTask? _existingTask;
  bool _loading = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _descriptionController = QuillController.basic();
    _whyController = QuillController.basic();
    if (widget.taskId != null) {
      _loadExisting();
    }
  }

  Future<void> _loadExisting() async {
    setState(() => _loading = true);
    final DayToDayTask? task =
        await ref.read(dayToDayTasksRepositoryProvider).getTaskById(widget.taskId!);
    if (!mounted) {
      return;
    }
    setState(() {
      _existingTask = task;
      _loading = false;
      if (task != null) {
        _titleController.text = task.title;
        if (task.description != null) {
          _descriptionController = BasirahRichTextEditor.createController(task.description!);
        }
        if (task.why != null) {
          _whyController = BasirahRichTextEditor.createController(task.why!);
        }
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _whyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title cannot be empty.')),
      );
      return;
    }

    setState(() => _saving = true);

    final String? descriptionJson = BasirahRichTextEditor.encodeController(_descriptionController);
    final String? whyJson = BasirahRichTextEditor.encodeController(_whyController);

    final Result<DayToDayTask> result;
    if (_existingTask == null) {
      result = await ref.read(createDayToDayTaskUseCaseProvider)(
        title: title,
        description: descriptionJson,
        why: whyJson,
      );
    } else {
      result = await ref.read(updateDayToDayTaskUseCaseProvider)(
        _existingTask!,
        title: title,
        description: descriptionJson,
        why: whyJson,
      );
    }

    if (!mounted) {
      return;
    }
    setState(() => _saving = false);

    result.when(
      success: (_) => context.pop(),
      failure: (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: LoadingView());
    }

    final bool isEdit = widget.taskId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Task' : 'New Task'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: <Widget>[
          BasirahTextField(
            label: 'Title',
            controller: _titleController,
            autofocus: !_loading && !isEdit,
          ),
          const SizedBox(height: AppSpacing.lg),
          BasirahRichTextEditor(
            controller: _descriptionController,
            label: 'Description',
            placeholder: 'Detail the habitual actions or tasks...',
          ),
          const SizedBox(height: AppSpacing.lg),
          BasirahRichTextEditor(
            controller: _whyController,
            label: 'Why this task? (optional)',
            placeholder: 'Reason for keeping this routine...',
          ),
          const SizedBox(height: AppSpacing.xl),
          BasirahPrimaryButton(
            label: isEdit ? 'Save Changes' : 'Create Task',
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
