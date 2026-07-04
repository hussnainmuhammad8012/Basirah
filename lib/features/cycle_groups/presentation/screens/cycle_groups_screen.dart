/// Manage optional cycle groups (plan section 7.10: "Grouping is optional.
/// The app should work perfectly without it, but it becomes useful when
/// the user notices that multiple cravings or procrastination loops
/// belong to the same broader life pattern.").
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/urge_enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/basirah_text_field.dart';
import '../../../../core/widgets/confirmation_sheet.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/entities/cycle_group.dart';
import '../controllers/cycle_groups_providers.dart';

class CycleGroupsScreen extends ConsumerWidget {
  const CycleGroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<CycleGroup>> groupsAsync = ref.watch(activeCycleGroupsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Cycle groups')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditor(context, ref),
        tooltip: 'Add cycle group',
        child: const Icon(Icons.add),
      ),
      body: groupsAsync.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
        data: (List<CycleGroup> groups) {
          if (groups.isEmpty) {
            return EmptyState(
              icon: Icons.hub_outlined,
              title: 'No cycle groups yet',
              message:
                  'Group related craving and procrastination cycles once you notice a broader pattern, '
                  'e.g. "Evening dopamine loop" or "Avoiding difficult tasks".',
              actionLabel: 'Create group',
              onAction: () => _showEditor(context, ref),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: groups.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) {
              final CycleGroup group = groups[index];
              return BasirahCard(
                onTap: () => _showEditor(context, ref, group: group),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(group.name, style: AppTypography.titleMedium),
                          if (group.description != null)
                            Text(group.description!, style: AppTypography.subtitle),
                          const SizedBox(height: 4),
                          Text(group.groupType.name, style: AppTypography.label),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (String action) async {
                        if (action == 'retire') {
                          final bool confirmed = await ConfirmationSheet.show(
                            context,
                            title: 'Retire this group?',
                            message: 'Cycles keep their history; the group is just hidden going forward.',
                            confirmLabel: 'Retire',
                            isDestructive: true,
                          );
                          if (confirmed) {
                            await ref.read(manageCycleGroupsUseCaseProvider).retire(group.id);
                          }
                        }
                      },
                      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                        const PopupMenuItem<String>(value: 'retire', child: Text('Retire')),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showEditor(BuildContext context, WidgetRef ref, {CycleGroup? group}) async {
    final TextEditingController nameController = TextEditingController(text: group?.name ?? '');
    final TextEditingController descriptionController =
        TextEditingController(text: group?.description ?? '');
    CycleGroupType groupType = group?.groupType ?? CycleGroupType.mixed;

    final bool? save = await showModalBottomSheet<bool>(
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
                Text(group == null ? 'New cycle group' : 'Edit cycle group',
                    style: AppTypography.titleLarge),
                const SizedBox(height: AppSpacing.md),
                BasirahTextField(label: 'Name', controller: nameController, autofocus: true),
                const SizedBox(height: AppSpacing.md),
                BasirahTextField(
                  label: 'Description',
                  controller: descriptionController,
                  maxLines: 2,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<CycleGroupType>(
                  initialValue: groupType,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: CycleGroupType.values
                      .map((CycleGroupType t) =>
                          DropdownMenuItem<CycleGroupType>(value: t, child: Text(t.name)))
                      .toList(),
                  onChanged: (CycleGroupType? value) =>
                      setModalState(() => groupType = value ?? groupType),
                ),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Save'),
                ),
              ],
            ),
          );
        },
      ),
    );

    final String name = nameController.text.trim();
    if (save == true && name.isNotEmpty) {
      final String? description =
          descriptionController.text.trim().isEmpty ? null : descriptionController.text.trim();
      if (group == null) {
        await ref.read(manageCycleGroupsUseCaseProvider).add(
              name: name,
              description: description,
              groupType: groupType,
            );
      } else {
        await ref.read(manageCycleGroupsUseCaseProvider).update(
              group,
              name: name,
              description: description,
              groupType: groupType,
            );
      }
    }
  }
}
