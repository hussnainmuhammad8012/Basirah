/// Read-only image gallery widget (plan section 4.9).
///
/// Watches attachments for a given owner and renders a horizontal list
/// of thumbnail cards. Tapped images could open full-screen if wanted, but for MVP
/// simple grid previews are sufficient.
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../domain/entities/attachment.dart';
import '../controllers/attachments_providers.dart';

class AttachmentsGallery extends ConsumerWidget {
  const AttachmentsGallery({
    super.key,
    required this.ownerType,
    required this.ownerId,
  });

  final String ownerType;
  final String ownerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Attachment>> attachmentsAsync = ref.watchAttachments(
      ownerType: ownerType,
      ownerId: ownerId,
    );

    return attachmentsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (Object err, _) => const SizedBox.shrink(),
      data: (List<Attachment> list) {
        if (list.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Attachments', style: AppTypography.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: list.length,
                itemBuilder: (BuildContext context, int index) {
                  final Attachment item = list[index];
                  final AsyncValue<String> absPathAsync = ref.watch(
                    attachmentAbsolutePathProvider(item.relativePath),
                  );

                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: AspectRatio(
                      aspectRatio: 1.0,
                      child: BasirahCard(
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
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
