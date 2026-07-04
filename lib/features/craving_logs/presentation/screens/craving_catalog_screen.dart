/// Craving catalog list and management screen (plan section 7.8, "Craving
/// screens": "Craving catalog list"). Also the main entry point into the
/// craving logs feature from the home screen's quick actions.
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
import '../../domain/entities/craving_catalog_item.dart';
import '../controllers/craving_logs_providers.dart';

class CravingCatalogScreen extends ConsumerWidget {
  const CravingCatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<CravingCatalogItem>> catalogAsync = ref.watch(activeCravingCatalogProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cravings'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.repeat_outlined),
            tooltip: 'Cycles',
            onPressed: () => context.push(RouteNames.cravingCycles),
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
        tooltip: 'Add craving',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: BasirahPrimaryButton(
              label: 'Log a craving',
              icon: Icons.bolt_outlined,
              onPressed: () => context.push(RouteNames.logCravingEvent),
            ),
          ),
          Expanded(
            child: catalogAsync.when(
              loading: () => const LoadingView(),
              error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
              data: (List<CravingCatalogItem> items) {
                if (items.isEmpty) {
                  return EmptyState(
                    icon: Icons.bolt_outlined,
                    title: 'No cravings tracked yet',
                    message: 'Add a craving type to start tracking its patterns over time.',
                    actionLabel: 'Add craving',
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
                    final CravingCatalogItem item = items[index];
                    return BasirahCard(
                      onTap: () => context.push(RouteNames.logCravingEventPath(catalogId: item.id)),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(item.name, style: AppTypography.titleMedium),
                                if (item.category != null)
                                  Text(item.category!, style: AppTypography.subtitle),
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
                                  title: 'Retire this craving?',
                                  message: 'It will be hidden from new entries. History is kept.',
                                  confirmLabel: 'Retire',
                                  isDestructive: true,
                                );
                                if (confirmed) {
                                  await ref.read(manageCravingCatalogUseCaseProvider).retire(item.id);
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

  Future<void> _showEditor(BuildContext context, WidgetRef ref, {CravingCatalogItem? item}) async {
    final TextEditingController nameController = TextEditingController(text: item?.name ?? '');
    final TextEditingController explanationController =
        TextEditingController(text: item?.explanation ?? '');
    final TextEditingController categoryController = TextEditingController(text: item?.category ?? '');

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
            Text(item == null ? 'New craving' : 'Edit craving', style: AppTypography.titleLarge),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(label: 'Name', controller: nameController, autofocus: true),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(label: 'Explanation', controller: explanationController, maxLines: 2),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(label: 'Category', controller: categoryController),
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
      final String? explanation =
          explanationController.text.trim().isEmpty ? null : explanationController.text.trim();
      final String? category =
          categoryController.text.trim().isEmpty ? null : categoryController.text.trim();
      if (item == null) {
        await ref.read(manageCravingCatalogUseCaseProvider).add(
              name: name,
              explanation: explanation,
              category: category,
            );
      } else {
        await ref.read(manageCravingCatalogUseCaseProvider).update(
              item,
              name: name,
              explanation: explanation,
              category: category,
            );
      }
    }
  }
}
