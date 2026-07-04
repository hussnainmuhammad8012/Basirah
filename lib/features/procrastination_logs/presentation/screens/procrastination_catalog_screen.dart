/// Procrastination catalog list and management screen (plan section 7.9).
/// Also the main entry point into the procrastination logs feature from
/// the home screen's quick actions.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/basirah_text_field.dart';
import '../../../../core/widgets/confirmation_sheet.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/entities/procrastination_catalog_item.dart';
import '../controllers/procrastination_logs_providers.dart';

class ProcrastinationCatalogScreen extends ConsumerWidget {
  const ProcrastinationCatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ProcrastinationCatalogItem>> catalogAsync =
        ref.watch(activeProcrastinationCatalogProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Procrastination'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.repeat_outlined),
            tooltip: 'Cycles',
            onPressed: () => context.push(RouteNames.procrastinationCycles),
          ),
          IconButton(
            icon: const Icon(Icons.hub_outlined),
            tooltip: 'Cycle groups',
            onPressed: () => context.push(RouteNames.cycleGroups),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditor(context, ref),
        tooltip: 'Add procrastination type',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: BasirahPrimaryButton(
              label: 'Log procrastination',
              icon: Icons.hourglass_bottom_outlined,
              onPressed: () => context.push(RouteNames.logProcrastinationEvent),
            ),
          ),
          Expanded(
            child: catalogAsync.when(
              loading: () => const LoadingView(),
              error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
              data: (List<ProcrastinationCatalogItem> items) {
                if (items.isEmpty) {
                  return EmptyState(
                    icon: Icons.hourglass_bottom_outlined,
                    title: 'No procrastination types tracked yet',
                    message: 'Add a type to start tracking avoidance patterns over time.',
                    actionLabel: 'Add type',
                    onAction: () => _showEditor(context, ref),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (BuildContext context, int index) {
                    final ProcrastinationCatalogItem item = items[index];
                    return BasirahCard(
                      onTap: () =>
                          context.push(RouteNames.logProcrastinationEventPath(catalogId: item.id)),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(item.name, style: AppTypography.titleMedium),
                                if (item.commonCause != null)
                                  Text(item.commonCause!, style: AppTypography.subtitle),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (String action) async {
                              if (action == 'edit') {
                                await _showEditor(context, ref, item: item);
                              } else if (action == 'retire') {
                                final bool confirmed = await ConfirmationSheet.show(
                                  context,
                                  title: 'Retire this type?',
                                  message: 'It will be hidden from new entries. History is kept.',
                                  confirmLabel: 'Retire',
                                  isDestructive: true,
                                );
                                if (confirmed) {
                                  await ref
                                      .read(manageProcrastinationCatalogUseCaseProvider)
                                      .retire(item.id);
                                }
                              }
                            },
                            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                              const PopupMenuItem<String>(value: 'edit', child: Text('Edit')),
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
          ),
        ],
      ),
    );
  }

  Future<void> _showEditor(
    BuildContext context,
    WidgetRef ref, {
    ProcrastinationCatalogItem? item,
  }) async {
    final TextEditingController nameController = TextEditingController(text: item?.name ?? '');
    final TextEditingController descriptionController =
        TextEditingController(text: item?.description ?? '');
    final TextEditingController commonCauseController =
        TextEditingController(text: item?.commonCause ?? '');
    final TextEditingController suggestedFixController =
        TextEditingController(text: item?.suggestedFix ?? '');

    final bool? save = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) => Padding(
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
            Text(item == null ? 'New type' : 'Edit type', style: AppTypography.titleLarge),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(label: 'Name', controller: nameController, autofocus: true),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(label: 'Description', controller: descriptionController, maxLines: 2),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(label: 'Common cause', controller: commonCauseController, maxLines: 2),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(label: 'Suggested fix', controller: suggestedFixController, maxLines: 2),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    final String name = nameController.text.trim();
    if (save == true && name.isNotEmpty) {
      String? textOrNull(String value) => value.trim().isEmpty ? null : value.trim();
      if (item == null) {
        await ref.read(manageProcrastinationCatalogUseCaseProvider).add(
              name: name,
              description: textOrNull(descriptionController.text),
              commonCause: textOrNull(commonCauseController.text),
              suggestedFix: textOrNull(suggestedFixController.text),
            );
      } else {
        await ref.read(manageProcrastinationCatalogUseCaseProvider).update(
              item,
              name: name,
              description: textOrNull(descriptionController.text),
              commonCause: textOrNull(commonCauseController.text),
              suggestedFix: textOrNull(suggestedFixController.text),
            );
      }
    }
  }
}
