/// Procrastination cycle detail with event timeline (plan section 7.9).
library;

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/domain/urge_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/basirah_text_field.dart';
import '../../../../core/widgets/basirah_rich_text_editor.dart';
import '../../../rich_notes/presentation/widgets/attachments_gallery.dart';
import '../../../../core/widgets/cycle_status_badge.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../cycle_groups/domain/entities/cycle_group.dart';
import '../../../cycle_groups/presentation/controllers/cycle_groups_providers.dart';
import '../../domain/entities/procrastination_cycle.dart';
import '../../domain/entities/procrastination_event.dart';
import '../controllers/procrastination_logs_providers.dart';

class ProcrastinationCycleDetailScreen extends ConsumerWidget {
  const ProcrastinationCycleDetailScreen({super.key, required this.cycleId});

  final String cycleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ProcrastinationCycle?> cycleAsync =
        ref.watch(procrastinationCycleByIdProvider(cycleId));
    final AsyncValue<List<ProcrastinationEvent>> eventsAsync =
        ref.watch(eventsForProcrastinationCycleProvider(cycleId));

    return Scaffold(
      appBar: AppBar(title: const Text('Procrastination cycle')),
      body: cycleAsync.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
        data: (ProcrastinationCycle? cycle) {
          if (cycle == null) {
            return const Center(child: Text('Cycle not found.'));
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      cycle.title ?? 'Procrastination cycle',
                      style: AppTypography.headlineMedium,
                    ),
                  ),
                  CycleStatusBadge(status: cycle.status),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Started ${DateTimeUtils.formatDateTime(cycle.startedAt)}'
                '${cycle.endedAt == null ? '' : ' \u2022 Ended ${DateTimeUtils.formatDateTime(cycle.endedAt!)}'}',
                style: AppTypography.subtitle,
              ),
              if (cycle.mainDelayedPart != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                const Text('Main delayed part', style: AppTypography.label),
                Text(cycle.mainDelayedPart!, style: AppTypography.bodyMedium),
              ],
              const SizedBox(height: AppSpacing.md),
              _CycleGroupRow(
                cycleGroupId: cycle.cycleGroupId,
                onTap: () => _showGroupPicker(context, ref, cycle),
              ),
              const SizedBox(height: AppSpacing.lg),
              BasirahPrimaryButton(
                label: 'Add another event to this cycle',
                icon: Icons.add,
                onPressed: () => context.push(
                  RouteNames.logProcrastinationEventPath(
                    catalogId: cycle.primaryProcrastinationCatalogId,
                    cycleId: cycle.id,
                    goalId: cycle.goalId,
                    requirementId: cycle.requirementId,
                  ),
                ),
              ),
              if (cycle.status == CycleStatus.active) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                BasirahSecondaryButton(
                  label: 'Resolve this cycle',
                  onPressed: () => _showResolveSheet(context, ref, cycle),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              const Text('Events', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              eventsAsync.when(
                loading: () => const LoadingView(),
                error: (Object error, StackTrace stackTrace) => Text('Error: $error'),
                data: (List<ProcrastinationEvent> events) {
                  if (events.isEmpty) {
                    return const Text('No events logged for this cycle yet.');
                  }
                  return Column(
                    children: events
                        .map((ProcrastinationEvent event) => _ProcrastinationEventTile(event: event))
                        .toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showResolveSheet(
    BuildContext context,
    WidgetRef ref,
    ProcrastinationCycle cycle,
  ) async {
    CycleStatus status = CycleStatus.resolved;
    final QuillController whatBrokeController = QuillController.basic();
    final QuillController reflectionController = QuillController.basic();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (BuildContext context, void Function(void Function()) setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              top: AppSpacing.lg,
              bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Text('Resolve cycle', style: AppTypography.titleLarge),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<CycleStatus>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const <DropdownMenuItem<CycleStatus>>[
                      DropdownMenuItem<CycleStatus>(value: CycleStatus.resolved, child: Text('Resolved')),
                      DropdownMenuItem<CycleStatus>(
                          value: CycleStatus.abandoned, child: Text('Abandoned')),
                      DropdownMenuItem<CycleStatus>(
                          value: CycleStatus.unresolved, child: Text('Unresolved')),
                    ],
                    onChanged: (CycleStatus? value) => setModalState(() => status = value ?? status),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  BasirahRichTextEditor(
                    label: 'What finally broke the cycle',
                    controller: whatBrokeController,
                    placeholder: 'What helped end this procrastination cycle...',
                    maxHeight: 120,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  BasirahRichTextEditor(
                    label: 'Reflection',
                    controller: reflectionController,
                    placeholder: 'What did you learn from this cycle...',
                    maxHeight: 150,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ElevatedButton(
                    onPressed: () async {
                      final String? whatBrokeJson = BasirahRichTextEditor.encodeController(whatBrokeController);
                      final String? reflectionJson = BasirahRichTextEditor.encodeController(reflectionController);
                      await ref.read(resolveProcrastinationCycleUseCaseProvider)(
                        cycle,
                        status: status,
                        whatBrokeCycle: whatBrokeJson,
                        reflection: reflectionJson,
                      );
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showGroupPicker(
    BuildContext context,
    WidgetRef ref,
    ProcrastinationCycle cycle,
  ) async {
    final List<CycleGroup> groups = await ref.read(activeCycleGroupsProvider.future);
    if (!context.mounted) {
      return;
    }

    final String? selected = await showModalBottomSheet<String?>(
      context: context,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              title: const Text('No group'),
              onTap: () => Navigator.of(context).pop(),
            ),
            ...groups.map(
              (CycleGroup group) => ListTile(
                title: Text(group.name),
                onTap: () => Navigator.of(context).pop(group.id),
              ),
            ),
          ],
        ),
      ),
    );

    if (selected == cycle.cycleGroupId) {
      return;
    }
    await ref.read(assignProcrastinationCycleGroupUseCaseProvider)(cycle, selected);
  }
}

class _CycleGroupRow extends ConsumerWidget {
  const _CycleGroupRow({required this.cycleGroupId, required this.onTap});

  final String? cycleGroupId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<CycleGroup>> groupsAsync = ref.watch(activeCycleGroupsProvider);
    final String label = groupsAsync.maybeWhen(
      data: (List<CycleGroup> groups) {
        if (cycleGroupId == null) {
          return 'No group';
        }
        final CycleGroup? match =
            groups.where((CycleGroup g) => g.id == cycleGroupId).firstOrNull;
        return match?.name ?? 'No group';
      },
      orElse: () => cycleGroupId == null ? 'No group' : '...',
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: Row(
        children: <Widget>[
          const Icon(Icons.hub_outlined, size: 18, color: AppColors.subtitle),
          const SizedBox(width: AppSpacing.xs),
          Text('Group: $label', style: AppTypography.subtitle),
          const SizedBox(width: AppSpacing.xs),
          const Icon(Icons.edit_outlined, size: 14, color: AppColors.subtitle),
        ],
      ),
    );
  }
}

class _ProcrastinationEventTile extends StatefulWidget {
  const _ProcrastinationEventTile({required this.event});

  final ProcrastinationEvent event;

  @override
  State<_ProcrastinationEventTile> createState() => _ProcrastinationEventTileState();
}

class _ProcrastinationEventTileState extends State<_ProcrastinationEventTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final ProcrastinationEvent event = widget.event;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: BasirahCard(
        child: InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.background,
                      child: Text('${event.sequenceInCycle ?? '-'}'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            DateTimeUtils.formatDateTime(event.startedAt),
                            style: AppTypography.bodyMedium,
                          ),
                          Text(
                            '${event.durationMinutes ?? "-"} min \u2022 ${event.outcome.name.toUpperCase()}',
                            style: AppTypography.subtitle,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      color: AppColors.subtitle,
                    ),
                  ],
                ),
                if (_expanded) ...<Widget>[
                  const Divider(height: AppSpacing.lg),
                  if (event.requirementPart != null) ...<Widget>[
                    Text('Requirement Part Delayed:', style: AppTypography.bodyMedium.copyWith(decoration: TextDecoration.underline)),
                    const SizedBox(height: 4),
                    BasirahRichTextDisplay(jsonString: event.requirementPart),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (event.whyThisPartCausedDelay != null) ...<Widget>[
                    Text('Why it caused procrastination:', style: AppTypography.bodyMedium.copyWith(decoration: TextDecoration.underline)),
                    const SizedBox(height: 4),
                    BasirahRichTextDisplay(jsonString: event.whyThisPartCausedDelay),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (event.emotionalState != null) ...<Widget>[
                    Text(
                      'Emotional State: ${event.emotionalState}',
                      style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (event.whatFixedIt != null) ...<Widget>[
                    Text('What finally fixed it:', style: AppTypography.bodyMedium.copyWith(decoration: TextDecoration.underline)),
                    const SizedBox(height: 4),
                    BasirahRichTextDisplay(jsonString: event.whatFixedIt),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (event.howReturned != null) ...<Widget>[
                    Text('How you returned to focus:', style: AppTypography.bodyMedium.copyWith(decoration: TextDecoration.underline)),
                    const SizedBox(height: 4),
                    BasirahRichTextDisplay(jsonString: event.howReturned),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (event.note != null) ...<Widget>[
                    Text('Notes:', style: AppTypography.bodyMedium.copyWith(decoration: TextDecoration.underline)),
                    const SizedBox(height: 4),
                    BasirahRichTextDisplay(jsonString: event.note),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  AttachmentsGallery(ownerType: 'procrastination_event', ownerId: event.id),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: <Widget>[
                      Chip(
                        label: Text('Difficulty: ${event.difficultyRating ?? "-"}/10'),
                        backgroundColor: AppColors.background,
                        side: BorderSide.none,
                        labelStyle: AppTypography.subtitle,
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      Chip(
                        label: Text('Clarity: ${event.clarityRating ?? "-"}/10'),
                        backgroundColor: AppColors.background,
                        side: BorderSide.none,
                        labelStyle: AppTypography.subtitle,
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      Chip(
                        label: Text('Energy: ${event.energyRating ?? "-"}/10'),
                        backgroundColor: AppColors.background,
                        side: BorderSide.none,
                        labelStyle: AppTypography.subtitle,
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
