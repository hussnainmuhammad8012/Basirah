/// Day start flow (plan section 7.6, "Day start flow"):
/// 1. Choose day type.
/// 2. Select goal(s) and/or requirement(s).
/// 3. Define planned work minutes per target.
/// 4. Define the three must-do commitments.
/// 5. Confirm.
///
/// Simplification (documented in docs/local/module_docs/day_planning.md):
/// requirement-based day types first pick one goal, then one or more of
/// that goal's requirements, rather than allowing requirements to be
/// picked across multiple goals in a single day.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_settings_keys.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../../../core/widgets/basirah_text_field.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../goals/domain/entities/goal.dart';
import '../../../goals/presentation/controllers/goals_providers.dart';
import '../../../requirements/domain/entities/requirement.dart';
import '../../../requirements/presentation/controllers/requirements_providers.dart';
import '../../domain/entities/day_plan.dart';
import '../../domain/usecases/start_day_usecase.dart';
import '../controllers/day_planning_providers.dart';

class DayStartScreen extends ConsumerStatefulWidget {
  const DayStartScreen({super.key});

  @override
  ConsumerState<DayStartScreen> createState() => _DayStartScreenState();
}

class _CommitmentInput {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();
  String? linkedGoalId;
  String? linkedRequirementId;

  void dispose() {
    titleController.dispose();
    detailsController.dispose();
  }
}

class _DayStartScreenState extends ConsumerState<DayStartScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;
  static const int _pageCount = 4;

  DayType _dayType = DayType.singleGoal;
  final Set<String> _selectedGoalIds = <String>{};
  String? _requirementSourceGoalId;
  final Set<String> _selectedRequirementIds = <String>{};
  final Map<String, TextEditingController> _plannedMinutesControllers =
      <String, TextEditingController>{};
  String _defaultPlannedMinutesText = '60';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDefaults());
  }

  /// Pre-fills the day type and planned-minutes fields from Settings'
  /// "Day planning" defaults (plan section 7.14), if the user has set any.
  Future<void> _loadDefaults() async {
    final dao = ref.read(appSettingsDaoProvider);
    final String? dayTypeName = await dao.getValue(AppSettingsKeys.defaultDayType);
    final String? minMinutesText = await dao.getValue(AppSettingsKeys.defaultMinimumWorkMinutes);
    if (!mounted) {
      return;
    }
    setState(() {
      _dayType = DayType.values.firstWhere(
        (DayType type) => type.name == dayTypeName,
        orElse: () => DayType.singleGoal,
      );
      _defaultPlannedMinutesText = minMinutesText ?? '60';
    });
  }

  final List<_CommitmentInput> _commitments = List<_CommitmentInput>.generate(
    3,
    (_) => _CommitmentInput(),
  );

  bool _submitting = false;

  @override
  void dispose() {
    _pageController.dispose();
    for (final TextEditingController c in _plannedMinutesControllers.values) {
      c.dispose();
    }
    for (final _CommitmentInput c in _commitments) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _isRequirementBased =>
      _dayType == DayType.singleRequirement || _dayType == DayType.multiRequirement;

  List<String> get _targetKeys => _isRequirementBased
      ? _selectedRequirementIds.map((String id) => 'req:$id').toList()
      : _selectedGoalIds.map((String id) => 'goal:$id').toList();

  TextEditingController _plannedController(String key) {
    return _plannedMinutesControllers.putIfAbsent(
      key,
      () => TextEditingController(text: _defaultPlannedMinutesText),
    );
  }

  bool _canGoNext() {
    switch (_pageIndex) {
      case 0:
        return true;
      case 1:
        return _isRequirementBased ? _selectedRequirementIds.isNotEmpty : _selectedGoalIds.isNotEmpty;
      case 2:
        return true;
      case 3:
        return _commitments.any((c) => c.titleController.text.trim().isNotEmpty);
      default:
        return true;
    }
  }

  void _next() {
    if (!_canGoNext()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete this step first.')),
      );
      return;
    }
    if (_pageIndex == _pageCount - 1) {
      _submit();
      return;
    }
    _pageController.nextPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
  }

  void _back() {
    if (_pageIndex == 0) {
      context.pop();
      return;
    }
    _pageController.previousPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);

    final List<TargetSelection> targets = _isRequirementBased
        ? _selectedRequirementIds
            .map((String id) => TargetSelection(
                  requirementId: id,
                  plannedMinutes: int.tryParse(_plannedController('req:$id').text.trim()),
                ))
            .toList()
        : _selectedGoalIds
            .map((String id) => TargetSelection(
                  goalId: id,
                  plannedMinutes: int.tryParse(_plannedController('goal:$id').text.trim()),
                ))
            .toList();

    final List<CommitmentDraft> commitments = _commitments
        .where((c) => c.titleController.text.trim().isNotEmpty)
        .map((c) => CommitmentDraft(
              title: c.titleController.text,
              details: c.detailsController.text.trim().isEmpty ? null : c.detailsController.text,
              linkedGoalId: c.linkedGoalId,
              linkedRequirementId: c.linkedRequirementId,
            ))
        .toList();

    final Result<DayPlan> result = await ref.read(startDayUseCaseProvider)(
      localDate: DateTime.now(),
      dayType: _dayType,
      targets: targets,
      commitments: commitments,
    );

    if (!mounted) {
      return;
    }
    setState(() => _submitting = false);

    result.when(
      success: (DayPlan dayPlan) => context.pushReplacement(RouteNames.dayDetailPath(dayPlan.id)),
      failure: (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: _back,
        ),
        title: const Text('Start your day'),
      ),
      body: Column(
        children: <Widget>[
          const SizedBox(height: AppSpacing.sm),
          _StepDots(count: _pageCount, index: _pageIndex),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (int index) => setState(() => _pageIndex = index),
              children: <Widget>[
                _DayTypeStep(
                  selected: _dayType,
                  onChanged: (DayType type) => setState(() {
                    _dayType = type;
                    _selectedGoalIds.clear();
                    _selectedRequirementIds.clear();
                    _requirementSourceGoalId = null;
                  }),
                ),
                _TargetSelectionStep(
                  dayType: _dayType,
                  selectedGoalIds: _selectedGoalIds,
                  requirementSourceGoalId: _requirementSourceGoalId,
                  selectedRequirementIds: _selectedRequirementIds,
                  onGoalsChanged: () => setState(() {}),
                  onRequirementSourceGoalChanged: (String? goalId) => setState(() {
                    _requirementSourceGoalId = goalId;
                    _selectedRequirementIds.clear();
                  }),
                ),
                _PlannedMinutesStep(
                  targetKeys: _targetKeys,
                  isRequirementBased: _isRequirementBased,
                  controllerFor: _plannedController,
                ),
                _CommitmentsStep(commitments: _commitments, targetKeys: _targetKeys),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: BasirahPrimaryButton(
              label: _pageIndex == _pageCount - 1 ? 'Start day' : 'Continue',
              isLoading: _submitting,
              onPressed: _next,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(count, (int i) {
        final bool active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          height: 6,
          width: active ? 20 : 6,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.border,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

class _DayTypeStep extends StatelessWidget {
  const _DayTypeStep({required this.selected, required this.onChanged});

  final DayType selected;
  final ValueChanged<DayType> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        const Text('What kind of day is today?', style: AppTypography.headlineMedium),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'Choose how you want to structure your focus today.',
          style: AppTypography.subtitle,
        ),
        const SizedBox(height: AppSpacing.lg),
        ...DayType.values.map((DayType type) => RadioListTile<DayType>(
              contentPadding: EdgeInsets.zero,
              title: Text(_label(type)),
              value: type,
              // ignore: deprecated_member_use
              groupValue: selected,
              // ignore: deprecated_member_use
              onChanged: (DayType? value) {
                if (value != null) {
                  onChanged(value);
                }
              },
            )),
      ],
    );
  }

  String _label(DayType type) => switch (type) {
        DayType.singleGoal => 'Focus on a single goal',
        DayType.multiGoal => 'Work across multiple goals',
        DayType.singleRequirement => 'Focus on a single requirement',
        DayType.multiRequirement => 'Work across multiple requirements',
      };
}

class _TargetSelectionStep extends ConsumerWidget {
  const _TargetSelectionStep({
    required this.dayType,
    required this.selectedGoalIds,
    required this.requirementSourceGoalId,
    required this.selectedRequirementIds,
    required this.onGoalsChanged,
    required this.onRequirementSourceGoalChanged,
  });

  final DayType dayType;
  final Set<String> selectedGoalIds;
  final String? requirementSourceGoalId;
  final Set<String> selectedRequirementIds;
  final VoidCallback onGoalsChanged;
  final ValueChanged<String?> onRequirementSourceGoalChanged;

  bool get _isRequirementBased =>
      dayType == DayType.singleRequirement || dayType == DayType.multiRequirement;

  bool get _isSingle => dayType == DayType.singleGoal || dayType == DayType.singleRequirement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Goal>> goalsAsync = ref.watch(allGoalsProvider);

    return goalsAsync.when(
      loading: () => const LoadingView(),
      error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
      data: (List<Goal> goals) {
        final List<Goal> activeGoals =
            goals.where((Goal g) => g.status != GoalStatus.completed && g.status != GoalStatus.abandoned).toList();

        if (activeGoals.isEmpty) {
          return const Center(child: Text('Create a goal first to start a day.'));
        }

        if (!_isRequirementBased) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: <Widget>[
              const Text('Which goal(s) will you work on?', style: AppTypography.headlineMedium),
              const SizedBox(height: AppSpacing.lg),
              ...activeGoals.map((Goal goal) => CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(goal.title),
                    value: selectedGoalIds.contains(goal.id),
                    onChanged: (bool? checked) {
                      if (_isSingle) {
                        selectedGoalIds.clear();
                      }
                      if (checked == true) {
                        selectedGoalIds.add(goal.id);
                      } else {
                        selectedGoalIds.remove(goal.id);
                      }
                      onGoalsChanged();
                    },
                  )),
            ],
          );
        }

        return ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            const Text('Which goal are these requirements from?', style: AppTypography.headlineMedium),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: requirementSourceGoalId,
              decoration: const InputDecoration(labelText: 'Goal'),
              items: activeGoals
                  .map((Goal g) => DropdownMenuItem<String>(value: g.id, child: Text(g.title)))
                  .toList(),
              onChanged: onRequirementSourceGoalChanged,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (requirementSourceGoalId != null)
              _RequirementPicker(
                goalId: requirementSourceGoalId!,
                allowMultiple: dayType == DayType.multiRequirement,
                selectedRequirementIds: selectedRequirementIds,
                onChanged: onGoalsChanged,
              ),
          ],
        );
      },
    );
  }
}

class _RequirementPicker extends ConsumerWidget {
  const _RequirementPicker({
    required this.goalId,
    required this.allowMultiple,
    required this.selectedRequirementIds,
    required this.onChanged,
  });

  final String goalId;
  final bool allowMultiple;
  final Set<String> selectedRequirementIds;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Requirement>> requirementsAsync =
        ref.watch(requirementsForGoalProvider(goalId));

    return requirementsAsync.when(
      loading: () => const LoadingView(),
      error: (Object error, StackTrace stackTrace) => Text('Error: $error'),
      data: (List<Requirement> requirements) {
        if (requirements.isEmpty) {
          return const Text('This goal has no requirements yet.');
        }
        return Column(
          children: requirements
              .map((Requirement r) => CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(r.title),
                    value: selectedRequirementIds.contains(r.id),
                    onChanged: (bool? checked) {
                      if (!allowMultiple) {
                        selectedRequirementIds.clear();
                      }
                      if (checked == true) {
                        selectedRequirementIds.add(r.id);
                      } else {
                        selectedRequirementIds.remove(r.id);
                      }
                      onChanged();
                    },
                  ))
              .toList(),
        );
      },
    );
  }
}

class _PlannedMinutesStep extends StatelessWidget {
  const _PlannedMinutesStep({
    required this.targetKeys,
    required this.isRequirementBased,
    required this.controllerFor,
  });

  final List<String> targetKeys;
  final bool isRequirementBased;
  final TextEditingController Function(String key) controllerFor;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        const Text('How many minutes do you plan to spend?', style: AppTypography.headlineMedium),
        const SizedBox(height: AppSpacing.sm),
        const Text('You can adjust this later during end-of-day review.', style: AppTypography.subtitle),
        const SizedBox(height: AppSpacing.lg),
        if (targetKeys.isEmpty) const Text('No targets selected yet.'),
        ...targetKeys.map((String key) {
          final String id = key.split(':').last;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: BasirahTextField(
              label: isRequirementBased ? 'Minutes for requirement $id' : 'Minutes for goal $id',
              controller: controllerFor(key),
              keyboardType: TextInputType.number,
            ),
          );
        }),
      ],
    );
  }
}

class _CommitmentsStep extends StatelessWidget {
  const _CommitmentsStep({required this.commitments, required this.targetKeys});

  final List<_CommitmentInput> commitments;
  final List<String> targetKeys;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        const Text('Your three must-do commitments', style: AppTypography.headlineMedium),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'What are the non-negotiable things you want to get done today?',
          style: AppTypography.subtitle,
        ),
        const SizedBox(height: AppSpacing.lg),
        for (int i = 0; i < commitments.length; i++) ...<Widget>[
          Text('Commitment ${i + 1}', style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          BasirahTextField(label: 'Title', controller: commitments[i].titleController),
          const SizedBox(height: AppSpacing.sm),
          BasirahTextField(
            label: 'Details (optional)',
            controller: commitments[i].detailsController,
            maxLines: 2,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ],
    );
  }
}
