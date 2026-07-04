/// Interactive image picker and gallery widget (plan section 4.9).
///
/// Prompts the user to pick an image from the gallery or camera using `image_picker`,
/// saves it securely to the local application directory via `AttachmentFileService`,
/// inserts metadata in the Drift `attachments` table, and shows a list of
/// thumbnails with quick deletion support.
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/confirmation_sheet.dart';
import '../../domain/entities/attachment.dart';
import '../controllers/attachments_providers.dart';

class AttachmentPicker extends ConsumerWidget {
  const AttachmentPicker({
    super.key,
    required this.ownerType,
    required this.ownerId,
  });

  final String ownerType;
  final String ownerId;

  Future<void> _pickImage(BuildContext context, WidgetRef ref, ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: source,
      maxWidth: 1000, // Optimize sizing to keep db/disk lightweight
      maxHeight: 1000,
      imageQuality: 85,
    );

    if (image == null) {
      return;
    }

    try {
      final fileService = ref.read(attachmentFileServiceProvider);
      final repository = ref.read(attachmentsRepositoryProvider);

      // Copy physical file to local secure app storage directory
      final String relativePath = await fileService.copyFileToSecureStorage(image.path);
      final int size = await File(image.path).length();

      final Attachment attachment = Attachment(
        id: const Uuid().v4(),
        ownerType: ownerType,
        ownerId: ownerId,
        fileName: p.basename(image.path),
        relativePath: relativePath,
        mimeType: 'image/${p.extension(image.path).replaceAll('.', '')}',
        fileSizeBytes: size,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await repository.saveAttachment(attachment);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save image: $e')),
        );
      }
    }
  }

  Future<void> _deleteAttachment(BuildContext context, WidgetRef ref, Attachment attachment) async {
    final bool confirmed = await ConfirmationSheet.show(
      context,
      title: 'Remove attachment?',
      message: 'This image will be permanently deleted from this record.',
      confirmLabel: 'Remove',
      isDestructive: true,
    );

    if (!confirmed) {
      return;
    }

    try {
      final fileService = ref.read(attachmentFileServiceProvider);
      final repository = ref.read(attachmentsRepositoryProvider);

      // Clean up physical file first, then delete database entry
      await fileService.deleteFile(attachment.relativePath);
      await repository.deleteAttachment(attachment.id);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete attachment: $e')),
        );
      }
    }
  }

  void _showSourceDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Photo Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(context, ref, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(context, ref, ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Attachment>> attachmentsAsync = ref.watchAttachments(
      ownerType: ownerType,
      ownerId: ownerId,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text('Attachments', style: AppTypography.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 120,
          child: attachmentsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (Object err, _) => Center(child: Text('Error: $err')),
            data: (List<Attachment> list) {
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: list.length + 1,
                itemBuilder: (BuildContext context, int index) {
                  if (index == list.length) {
                    // "Add Image" placeholder card
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: AspectRatio(
                        aspectRatio: 1.0,
                        child: BasirahCard(
                          child: InkWell(
                            onTap: () => _showSourceDialog(context, ref),
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Icon(Icons.add_photo_alternate_outlined, color: AppColors.primary),
                                SizedBox(height: 4),
                                Text('Add Photo', style: AppTypography.subtitle),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  final Attachment item = list[index];
                  final AsyncValue<String> absPathAsync = ref.watch(
                    attachmentAbsolutePathProvider(item.relativePath),
                  );

                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: AspectRatio(
                      aspectRatio: 1.0,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          BasirahCard(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                              child: absPathAsync.when(
                                loading: () => const Center(child: CircularProgressIndicator()),
                                error: (Object err, _) => const Icon(Icons.error_outline),
                                data: (String path) => Image.file(
                                  File(path),
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, _, _) => const Icon(Icons.broken_image_outlined),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: -4,
                            right: -4,
                            child: GestureDetector(
                              onTap: () => _deleteAttachment(context, ref, item),
                              child: const CircleAvatar(
                                radius: 10,
                                backgroundColor: AppColors.danger,
                                child: Icon(Icons.close, size: 12, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
