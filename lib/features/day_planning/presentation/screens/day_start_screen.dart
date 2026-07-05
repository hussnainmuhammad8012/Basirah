/// Day start flow (plan section 7.6, "Day start flow"):
/// 1. Choose day mode (Single Goal vs Multi Goal).
/// 2. Select goal(s) and drill down into requirements.
/// 3. Define planned work minutes per target.
/// 4. Select/create day-to-day habitual tasks.
/// 5. Define must-do commitments.
/// 6. Confirm and submit.
library;

import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' hide Text;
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
import '../../../../core/widgets/basirah_rich_text_editor.dart';
import '../../../../core/widgets/basirah_text_field.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../day_to_day_tasks/domain/entities/day_to_day_task.dart';
import '../../../day_to_day_tasks/presentation/controllers/day_to_day_tasks_providers.dart';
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
  final QuillController detailsController = QuillController.basic();
  String? linkedGoalId;
  String? linkedRequirementId;

  void dispose() {
    titleController.dispose();
    detailsController.dispose();
  }
}

class _TargetItem {
  const _TargetItem({this.goalId, this.requirementId});

  final String? goalId;
  final String? requirementId;

  String get key => requirementId != null ? 'req:$requirementId' : 'goal:$goalId';
}

class _DayStartScreenState extends ConsumerState<DayStartScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;
  static const int _pageCount = 5;

  bool _isSingleGoalFlow = true;

  // Single Goal Selection State
  String? _singleGoalId;
  bool _singleGoalFocusReqs = false;
  bool _singleGoalAllowMultiReqs = false;
  final Set<String> _singleGoalReqIds = <String>{};

  // Multi Goal Selection State
  final Set<String> _selectedMultiGoalIds = <String>{};
  final Map<String, bool> _multiGoalFocusReqs = <String, bool>{};
  final Map<String, bool> _multiGoalAllowMultiReqs = <String, bool>{};
  final Map<String, Set<String>> _multiGoalReqIds = <String, Set<String>>{};

  // Day-to-Day Tasks Selection State
  final Set<String> _selectedDayToDayTaskIds = <String>{};

  final Map<String, TextEditingController> _plannedMinutesControllers =
      <String, TextEditingController>{};
  String _defaultPlannedMinutesText = '60';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDefaults());
  }

  Future<void> _loadDefaults() async {
    final dao = ref.read(appSettingsDaoProvider);
    final String? minMinutesText = await dao.getValue(AppSettingsKeys.defaultMinimumWorkMinutes);
    if (!mounted) {
      return;
    }
    setState(() {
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

  List<_TargetItem> get _selectedTargets {
    final List<_TargetItem> items = <_TargetItem>[];
    if (_isSingleGoalFlow) {
      final String? gId = _singleGoalId;
      if (gId != null) {
        if (_singleGoalFocusReqs) {
          for (final String reqId in _singleGoalReqIds) {
            items.add(_TargetItem(goalId: gId, requirementId: reqId));
          }
        } else {
          items.add(_TargetItem(goalId: gId));
        }
      }
    } else {
      for (final String gId in _selectedMultiGoalIds) {
        final bool focusReqs = _multiGoalFocusReqs[gId] ?? false;
        if (focusReqs) {
          final Set<String> reqIds = _multiGoalReqIds[gId] ?? <String>{};
          for (final String reqId in reqIds) {
            items.add(_TargetItem(goalId: gId, requirementId: reqId));
          }
        } else {
          items.add(_TargetItem(goalId: gId));
        }
      }
    }
    return items;
  }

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
        return _selectedTargets.isNotEmpty;
      case 2:
        return true;
      case 3:
        return true;
      case 4:
        return _commitments.any((c) => c.titleController.text.trim().isNotEmpty);
      default:
        return true;
    }
  }

  void _next() {
    if (!_canGoNext()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one goal or requirement.')),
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

    final List<TargetSelection> targets = _selectedTargets
        .map((_TargetItem item) => TargetSelection(
              goalId: item.goalId,
              requirementId: item.requirementId,
              plannedMinutes: int.tryParse(_plannedController(item.key).text.trim()),
            ))
        .toList();

    final List<CommitmentDraft> commitments = _commitments
        .where((c) => c.titleController.text.trim().isNotEmpty)
        .map((c) => CommitmentDraft(
              title: c.titleController.text,
              details: BasirahRichTextEditor.encodeController(c.detailsController),
              linkedGoalId: c.linkedGoalId,
              linkedRequirementId: c.linkedRequirementId,
            ))
        .toList();

    // Load selected Day-to-Day Tasks
    final List<DayToDayTask> activeTasks =
        await ref.read(dayToDayTasksRepositoryProvider).getActiveTasks();
    final List<DayToDayTask> selectedTasks = activeTasks
        .where((DayToDayTask t) => _selectedDayToDayTaskIds.contains(t.id))
        .toList();

    // Map Resolved DayType
    DayType resolvedDayType;
    if (_isSingleGoalFlow) {
      if (_singleGoalFocusReqs) {
        resolvedDayType = _singleGoalAllowMultiReqs
            ? DayType.multiRequirement
            : DayType.singleRequirement;
      } else {
        resolvedDayType = DayType.singleGoal;
      }
    } else {
      resolvedDayType = DayType.multiGoal;
    }

    final Result<DayPlan> result = await ref.read(startDayUseCaseProvider)(
      localDate: DateTime.now(),
      dayType: resolvedDayType,
      targets: targets,
      commitments: commitments,
      dayToDayTasks: selectedTasks,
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

  Future<void> _showCreateTaskDialog() async {
    final TextEditingController titleController = TextEditingController();
    final QuillController descriptionController = QuillController.basic();
    final QuillController whyController = QuillController.basic();

    final bool? result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('New day-to-day task'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 450,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  BasirahTextField(
                    label: 'Title',
                    controller: titleController,
                    autofocus: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  BasirahRichTextEditor(
                    controller: descriptionController,
                    label: 'Description',
                    placeholder: 'What is this task about...',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  BasirahRichTextEditor(
                    controller: whyController,
                    label: 'Why this task (optional)',
                    placeholder: 'Reason for this daily routine...',
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Create'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      final String title = titleController.text.trim();
      if (title.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Title cannot be empty.')),
          );
        }
        return;
      }
      final String? descJson = BasirahRichTextEditor.encodeController(descriptionController);
      final String? whyJson = BasirahRichTextEditor.encodeController(whyController);

      final Result<DayToDayTask> createResult = await ref.read(createDayToDayTaskUseCaseProvider)(
        title: title,
        description: descJson,
        why: whyJson,
      );

      createResult.when(
        success: (DayToDayTask task) {
          setState(() {
            _selectedDayToDayTaskIds.add(task.id);
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Task "${task.title}" created successfully.')),
            );
          }
        },
        failure: (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(failure.message)),
            );
          }
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Prefill default goal if null synchronously during build
    final AsyncValue<List<Goal>> goalsAsync = ref.watch(allGoalsProvider);
    final List<Goal> activeGoals = goalsAsync.value
            ?.where((Goal g) => g.status != GoalStatus.completed && g.status != GoalStatus.abandoned)
            .toList() ??
        const <Goal>[];
    if (_singleGoalId == null && activeGoals.isNotEmpty) {
      _singleGoalId = activeGoals.first.id;
    }

    final List<_TargetItem> currentTargets = _selectedTargets;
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
                  isSingleGoal: _isSingleGoalFlow,
                  onChanged: (bool isSingle) => setState(() {
                    _isSingleGoalFlow = isSingle;
                  }),
                ),
                _TargetSelectionStep(
                  isSingleGoalFlow: _isSingleGoalFlow,
                  singleGoalId: _singleGoalId,
                  singleGoalFocusReqs: _singleGoalFocusReqs,
                  singleGoalAllowMultiReqs: _singleGoalAllowMultiReqs,
                  singleGoalReqIds: _singleGoalReqIds,
                  selectedMultiGoalIds: _selectedMultiGoalIds,
                  multiGoalFocusReqs: _multiGoalFocusReqs,
                  multiGoalAllowMultiReqs: _multiGoalAllowMultiReqs,
                  multiGoalReqIds: _multiGoalReqIds,
                  onChanged: () => setState(() {}),
                  onGoalSelected: (String goalId) => setState(() {
                    _singleGoalId = goalId;
                    _singleGoalReqIds.clear();
                  }),
                ),
                _PlannedMinutesStep(
                  targets: currentTargets,
                  controllerFor: _plannedController,
                ),
                _DayToDayTasksStep(
                  selectedTaskIds: _selectedDayToDayTaskIds,
                  onChanged: () => setState(() {}),
                  onCreateNewTask: _showCreateTaskDialog,
                ),
                _CommitmentsStep(
                  commitments: _commitments,
                  targets: currentTargets,
                ),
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
  const _DayTypeStep({required this.isSingleGoal, required this.onChanged});

  final bool isSingleGoal;
  final ValueChanged<bool> onChanged;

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
        RadioListTile<bool>(
          contentPadding: EdgeInsets.zero,
          title: const Text('Focus on a single goal'),
          subtitle: const Text('Dedicate your day entirely to one primary pursuit.'),
          value: true,
          groupValue: isSingleGoal,
          onChanged: (bool? val) {
            if (val != null) {
              onChanged(val);
            }
          },
        ),
        RadioListTile<bool>(
          contentPadding: EdgeInsets.zero,
          title: const Text('Work across multiple goals'),
          subtitle: const Text('Balance progress on multiple active objectives.'),
          value: false,
          groupValue: isSingleGoal,
          onChanged: (bool? val) {
            if (val != null) {
              onChanged(val);
            }
          },
        ),
      ],
    );
  }
}

class _TargetSelectionStep extends ConsumerWidget {
  const _TargetSelectionStep({
    required this.isSingleGoalFlow,
    required this.singleGoalId,
    required this.singleGoalFocusReqs,
    required this.singleGoalAllowMultiReqs,
    required this.singleGoalReqIds,
    required this.selectedMultiGoalIds,
    required this.multiGoalFocusReqs,
    required this.multiGoalAllowMultiReqs,
    required this.multiGoalReqIds,
    required this.onChanged,
    required this.onGoalSelected,
  });

  final bool isSingleGoalFlow;
  final String? singleGoalId;
  final bool singleGoalFocusReqs;
  final bool singleGoalAllowMultiReqs;
  final Set<String> singleGoalReqIds;

  final Set<String> selectedMultiGoalIds;
  final Map<String, bool> multiGoalFocusReqs;
  final Map<String, bool> multiGoalAllowMultiReqs;
  final Map<String, Set<String>> multiGoalReqIds;

  final VoidCallback onChanged;
  final ValueChanged<String> onGoalSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Goal>> goalsAsync = ref.watch(allGoalsProvider);

    return goalsAsync.when(
      loading: () => const LoadingView(),
      error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
      data: (List<Goal> goals) {
        final List<Goal> activeGoals = goals
            .where((Goal g) => g.status != GoalStatus.completed && g.status != GoalStatus.abandoned)
            .toList();

        if (activeGoals.isEmpty) {
          return const Center(child: Text('Create a goal first to start a day.'));
        }

        if (isSingleGoalFlow) {
          return _buildSingleGoalSelection(context, ref, activeGoals);
        } else {
          return _buildMultiGoalSelection(context, ref, activeGoals);
        }
      },
    );
  }

  Widget _buildSingleGoalSelection(BuildContext context, WidgetRef ref, List<Goal> activeGoals) {
    final String? currentGoalId = singleGoalId;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        const Text('Which goal will you work on?', style: AppTypography.headlineMedium),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<String>(
          value: currentGoalId,
          decoration: const InputDecoration(labelText: 'Select Goal'),
          items: activeGoals
              .map((Goal g) => DropdownMenuItem<String>(value: g.id, child: Text(g.title)))
              .toList(),
          onChanged: (String? val) {
            if (val != null) {
              onGoalSelected(val);
            }
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        if (currentGoalId != null)
          _GoalRequirementsConfigurator(
            goalId: currentGoalId,
            focusReqs: singleGoalFocusReqs,
            allowMultiReqs: singleGoalAllowMultiReqs,
            selectedReqIds: singleGoalReqIds,
            onFocusReqsChanged: (bool val) {
              singleGoalReqIds.clear();
              onChanged();
            },
            onAllowMultiReqsChanged: (bool val) {
              singleGoalReqIds.clear();
              onChanged();
            },
            onReqSelectionChanged: onChanged,
          ),
      ],
    );
  }

  Widget _buildMultiGoalSelection(BuildContext context, WidgetRef ref, List<Goal> activeGoals) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        const Text('Which goals will you work on?', style: AppTypography.headlineMedium),
        const SizedBox(height: AppSpacing.sm),
        const Text('Select all goals you will progress today.', style: AppTypography.subtitle),
        const SizedBox(height: AppSpacing.md),
        ...activeGoals.map((Goal goal) {
          final bool isSelected = selectedMultiGoalIds.contains(goal.id);
          return Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(goal.title, style: AppTypography.titleMedium),
                    value: isSelected,
                    onChanged: (bool? checked) {
                      if (checked == true) {
                        selectedMultiGoalIds.add(goal.id);
                      } else {
                        selectedMultiGoalIds.remove(goal.id);
                        multiGoalFocusReqs.remove(goal.id);
                        multiGoalAllowMultiReqs.remove(goal.id);
                        multiGoalReqIds.remove(goal.id);
                      }
                      onChanged();
                    },
                  ),
                  if (isSelected) ...<Widget>[
                    const Divider(),
                    _GoalRequirementsConfigurator(
                      goalId: goal.id,
                      focusReqs: multiGoalFocusReqs[goal.id] ?? false,
                      allowMultiReqs: multiGoalAllowMultiReqs[goal.id] ?? false,
                      selectedReqIds: multiGoalReqIds.putIfAbsent(goal.id, () => <String>{}),
                      onFocusReqsChanged: (bool val) {
                        multiGoalFocusReqs[goal.id] = val;
                        multiGoalReqIds[goal.id]?.clear();
                        onChanged();
                      },
                      onAllowMultiReqsChanged: (bool val) {
                        multiGoalAllowMultiReqs[goal.id] = val;
                        multiGoalReqIds[goal.id]?.clear();
                        onChanged();
                      },
                      onReqSelectionChanged: onChanged,
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _GoalRequirementsConfigurator extends ConsumerWidget {
  const _GoalRequirementsConfigurator({
    required this.goalId,
    required this.focusReqs,
    required this.allowMultiReqs,
    required this.selectedReqIds,
    required this.onFocusReqsChanged,
    required this.onAllowMultiReqsChanged,
    required this.onReqSelectionChanged,
  });

  final String goalId;
  final bool focusReqs;
  final bool allowMultiReqs;
  final Set<String> selectedReqIds;
  final ValueChanged<bool> onFocusReqsChanged;
  final ValueChanged<bool> onAllowMultiReqsChanged;
  final VoidCallback onReqSelectionChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Requirement>> requirementsAsync = ref.watch(requirementsForGoalProvider(goalId));

    return requirementsAsync.when(
      loading: () => const LoadingView(),
      error: (err, stack) => Text('Error: $err'),
      data: (List<Requirement> requirements) {
        if (requirements.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Text(
              'This goal has no requirements yet. You will focus on the goal itself.',
              style: AppTypography.subtitle,
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Text('Work target: ', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: AppSpacing.sm),
                ChoiceChip(
                  label: const Text('Goal directly'),
                  selected: !focusReqs,
                  onSelected: (bool selected) {
                    if (selected) {
                      onFocusReqsChanged(false);
                    }
                  },
                ),
                const SizedBox(width: AppSpacing.sm),
                ChoiceChip(
                  label: const Text('Specific requirements'),
                  selected: focusReqs,
                  onSelected: (bool selected) {
                    if (selected) {
                      onFocusReqsChanged(true);
                    }
                  },
                ),
              ],
            ),
            if (focusReqs) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: <Widget>[
                  const Text('Select: ', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    label: const Text('Single requirement'),
                    selected: !allowMultiReqs,
                    onSelected: (bool selected) {
                      if (selected) {
                        onAllowMultiReqsChanged(false);
                      }
                    },
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    label: const Text('Multiple requirements'),
                    selected: allowMultiReqs,
                    onSelected: (bool selected) {
                      if (selected) {
                        onAllowMultiReqsChanged(true);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ...requirements.map((Requirement r) {
                final bool isChecked = selectedReqIds.contains(r.id);
                return CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(r.title),
                  value: isChecked,
                  onChanged: (bool? checked) {
                    if (!allowMultiReqs) {
                      selectedReqIds.clear();
                    }
                    if (checked == true) {
                      selectedReqIds.add(r.id);
                    } else {
                      selectedReqIds.remove(r.id);
                    }
                    onReqSelectionChanged();
                  },
                );
              }),
            ],
          ],
        );
      },
    );
  }
}

class _PlannedMinutesStep extends StatelessWidget {
  const _PlannedMinutesStep({
    required this.targets,
    required this.controllerFor,
  });

  final List<_TargetItem> targets;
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
        if (targets.isEmpty) const Text('No targets selected yet.'),
        ...targets.map((_TargetItem item) => _PlannedMinutesInput(
              item: item,
              controller: controllerFor(item.key),
            )),
      ],
    );
  }
}

class _PlannedMinutesInput extends ConsumerWidget {
  const _PlannedMinutesInput({
    required this.item,
    required this.controller,
  });

  final _TargetItem item;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String title = 'Untitled target';
    if (item.requirementId != null) {
      final req = ref.watch(requirementByIdProvider(item.requirementId!)).value;
      final goal = item.goalId != null ? ref.watch(goalByIdProvider(item.goalId!)).value : null;
      title = req != null ? (goal != null ? '${req.title} (${goal.title})' : req.title) : title;
    } else if (item.goalId != null) {
      final goal = ref.watch(goalByIdProvider(item.goalId!)).value;
      title = goal?.title ?? title;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: BasirahTextField(
        label: 'Planned minutes for $title',
        controller: controller,
        keyboardType: TextInputType.number,
      ),
    );
  }
}

class _DayToDayTasksStep extends ConsumerWidget {
  const _DayToDayTasksStep({
    required this.selectedTaskIds,
    required this.onChanged,
    required this.onCreateNewTask,
  });

  final Set<String> selectedTaskIds;
  final VoidCallback onChanged;
  final VoidCallback onCreateNewTask;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTasksAsync = ref.watch(activeDayToDayTasksProvider);

    return activeTasksAsync.when(
      loading: () => const LoadingView(),
      error: (err, stack) => Center(child: Text('Error: $err')),
      data: (tasks) {
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            const Text('Day-to-day habitual tasks', style: AppTypography.headlineMedium),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Select which habitual or routine tasks you will track today.',
              style: AppTypography.subtitle,
            ),
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Create new task template'),
                onPressed: onCreateNewTask,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (tasks.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Text('No active habitual tasks found. Create one above to get started.'),
              ),
            ...tasks.map((task) {
              final description = task.description;
              final cleanDescription = description != null && description.trim().isNotEmpty
                  ? (description.startsWith('[') ? 'Rich text content' : description)
                  : 'No description';

              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(task.title),
                subtitle: Text(cleanDescription, maxLines: 1, overflow: TextOverflow.ellipsis),
                value: selectedTaskIds.contains(task.id),
                onChanged: (bool? checked) {
                  if (checked == true) {
                    selectedTaskIds.add(task.id);
                  } else {
                    selectedTaskIds.remove(task.id);
                  }
                  onChanged();
                },
              );
            }),
          ],
        );
      },
    );
  }
}

class _CommitmentsStep extends ConsumerWidget {
  const _CommitmentsStep({required this.commitments, required this.targets});

  final List<_CommitmentInput> commitments;
  final List<_TargetItem> targets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          BasirahRichTextEditor(
            label: 'Details (optional)',
            controller: commitments[i].detailsController,
            placeholder: 'Add details about this commitment...',
            maxHeight: 120,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ],
    );
  }
}
