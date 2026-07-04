/// Procrastination cycle detail with event timeline (plan section 7.9).
library;

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/domain/urge_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/basirah_text_field.dart';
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
                'Started ${cycle.startedAt.toLocal().toString().split('.').first}'
                '${cycle.endedAt == null ? '' : ' \u2022 Ended ${cycle.endedAt!.toLocal().toString().split('.').first}'}',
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
                        .map(
                          (ProcrastinationEvent event) => Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: BasirahCard(
                              child: Row(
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
                                          event.startedAt.toLocal().toString().split('.').first,
                                          style: AppTypography.bodyMedium,
                                        ),
                                        Text(
                                          '${event.durationMinutes ?? '-'} min \u2022 ${event.outcome.name}',
                                          style: AppTypography.subtitle,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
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
    final TextEditingController whatBrokeController = TextEditingController();
    final TextEditingController reflectionController = TextEditingController();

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
                BasirahTextField(
                  label: 'What finally broke the cycle',
                  controller: whatBrokeController,
                  maxLines: 2,
                ),
                const SizedBox(height: AppSpacing.md),
                BasirahTextField(
                  label: 'Reflection',
                  controller: reflectionController,
                  maxLines: 3,
                ),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: () async {
                    await ref.read(resolveProcrastinationCycleUseCaseProvider)(
                      cycle,
                      status: status,
                      whatBrokeCycle: whatBrokeController.text.trim().isEmpty
                          ? null
                          : whatBrokeController.text.trim(),
                      reflection: reflectionController.text.trim().isEmpty
                          ? null
                          : reflectionController.text.trim(),
                    );
                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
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
