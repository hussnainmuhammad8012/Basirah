/// Manage the custom grounding notes shown during the 90-second timer
/// (plan section 7.7, "Grounding notes").
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/basirah_text_field.dart';
import '../../../../core/widgets/confirmation_sheet.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/entities/grounding_note.dart';
import '../../domain/usecases/manage_grounding_notes_usecase.dart';
import '../controllers/urge_timer_providers.dart';

class GroundingNotesScreen extends ConsumerWidget {
  const GroundingNotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<GroundingNote>> notesAsync = ref.watch(allGroundingNotesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Grounding notes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditor(context, ref),
        tooltip: 'Add grounding note',
        child: const Icon(Icons.add),
      ),
      body: notesAsync.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
        data: (List<GroundingNote> notes) {
          if (notes.isEmpty) {
            return EmptyState(
              icon: Icons.format_quote_outlined,
              title: 'No grounding notes yet',
              message: 'Add short reminders to see while the 90-second timer runs.',
              actionLabel: 'Add a note',
              onAction: () => _showEditor(context, ref),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: notes.length,
            itemBuilder: (BuildContext context, int index) {
              final GroundingNote note = notes[index];
              return Card(
                child: ListTile(
                  title: Text(note.body),
                  subtitle: note.isActive ? null : const Text('Inactive'),
                  onTap: () => _showEditor(context, ref, note: note),
                  trailing: PopupMenuButton<String>(
                    onSelected: (String action) async {
                      final ManageGroundingNotesUseCase useCase =
                          ref.read(manageGroundingNotesUseCaseProvider);
                      if (action == 'toggle') {
                        await useCase.setActive(note, !note.isActive);
                      } else if (action == 'delete') {
                        final bool confirmed = await ConfirmationSheet.show(
                          context,
                          title: 'Delete note?',
                          message: 'This grounding note will be removed.',
                          confirmLabel: 'Delete',
                          isDestructive: true,
                        );
                        if (confirmed) {
                          await useCase.delete(note.id);
                        }
                      }
                    },
                    itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'toggle',
                        child: Text(note.isActive ? 'Mark inactive' : 'Mark active'),
                      ),
                      const PopupMenuItem<String>(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showEditor(BuildContext context, WidgetRef ref, {GroundingNote? note}) async {
    final TextEditingController controller = TextEditingController(text: note?.body ?? '');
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
            Text(note == null ? 'New grounding note' : 'Edit grounding note'),
            const SizedBox(height: AppSpacing.md),
            BasirahTextField(
              label: 'Note',
              controller: controller,
              maxLines: 3,
              autofocus: true,
            ),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    final String body = controller.text.trim();
    if (save == true && body.isNotEmpty) {
      final ManageGroundingNotesUseCase useCase = ref.read(manageGroundingNotesUseCaseProvider);
      if (note == null) {
        await useCase.add(body: body);
      } else {
        await useCase.update(note, body: body);
      }
    }
  }
}
