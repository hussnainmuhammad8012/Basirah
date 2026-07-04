/// Bottom sheet used to log a work entry against a specific day target
/// (plan section 7.6, "Work entries").
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../../../core/widgets/basirah_text_field.dart';
import '../../domain/entities/day_target.dart';
import '../controllers/day_planning_providers.dart';

class WorkEntryFormSheet extends ConsumerStatefulWidget {
  const WorkEntryFormSheet({super.key, required this.dayPlanId, required this.target});

  final String dayPlanId;
  final DayTarget target;

  static Future<void> show(
    BuildContext context, {
    required String dayPlanId,
    required DayTarget target,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: WorkEntryFormSheet(dayPlanId: dayPlanId, target: target),
      ),
    );
  }

  @override
  ConsumerState<WorkEntryFormSheet> createState() => _WorkEntryFormSheetState();
}

class _WorkEntryFormSheetState extends ConsumerState<WorkEntryFormSheet> {
  final TextEditingController _minutesController = TextEditingController();
  final TextEditingController _qualityController = TextEditingController();
  final TextEditingController _whatWorkedOnController = TextEditingController();
  final TextEditingController _coveredController = TextEditingController();
  final TextEditingController _leftController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _minutesController.dispose();
    _qualityController.dispose();
    _whatWorkedOnController.dispose();
    _coveredController.dispose();
    _leftController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final int? minutes = int.tryParse(_minutesController.text.trim());
    if (minutes == null || minutes <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter how many minutes you worked.')),
      );
      return;
    }

    setState(() => _submitting = true);
    final result = await ref.read(logWorkEntryUseCaseProvider)(
      dayPlanId: widget.dayPlanId,
      goalId: widget.target.goalId,
      requirementId: widget.target.requirementId,
      workedMinutes: minutes,
      qualityRating: int.tryParse(_qualityController.text.trim()),
      whatWorkedOn: _whatWorkedOnController.text.trim().isEmpty ? null : _whatWorkedOnController.text,
      covered: _coveredController.text.trim().isEmpty ? null : _coveredController.text,
      left: _leftController.text.trim().isEmpty ? null : _leftController.text,
    );

    if (!mounted) {
      return;
    }
    setState(() => _submitting = false);

    result.when(
      success: (_) => Navigator.of(context).pop(),
      failure: (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Log work', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(
              label: 'Minutes worked',
              controller: _minutesController,
              keyboardType: TextInputType.number,
              autofocus: true,
            ),
            const SizedBox(height: AppSpacing.sm),
            BasirahTextField(
              label: 'Quality of time (1-10, optional)',
              controller: _qualityController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppSpacing.sm),
            BasirahTextField(
              label: 'What did you work on?',
              controller: _whatWorkedOnController,
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.sm),
            BasirahTextField(label: 'What did you cover?', controller: _coveredController, maxLines: 2),
            const SizedBox(height: AppSpacing.sm),
            BasirahTextField(label: 'What is left?', controller: _leftController, maxLines: 2),
            const SizedBox(height: AppSpacing.lg),
            BasirahPrimaryButton(label: 'Save', isLoading: _submitting, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
