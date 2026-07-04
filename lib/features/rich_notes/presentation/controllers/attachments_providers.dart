/// Providers managing the attachments feature dependencies and reactive data streams.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/attachments_repository_impl.dart';
import '../../data/services/attachment_file_service.dart';
import '../../domain/entities/attachment.dart';
import '../../domain/repositories/attachments_repository.dart';

final Provider<AttachmentFileService> attachmentFileServiceProvider =
    Provider<AttachmentFileService>((Ref ref) => const AttachmentFileService());

final Provider<AttachmentsRepository> attachmentsRepositoryProvider =
    Provider<AttachmentsRepository>((Ref ref) {
  return AttachmentsRepositoryImpl(ref.watch(attachmentsDaoProvider));
});

/// Watches all attachments linked to a specific database record (e.g. goal, requirement).
final StreamProviderFamily<List<Attachment>, OwnerKey> attachmentsForOwnerProvider =
    StreamProvider.family<List<Attachment>, OwnerKey>((Ref ref, OwnerKey key) {
  return ref
      .watch(attachmentsRepositoryProvider)
      .watchAttachmentsForOwner(key.ownerType, key.ownerId);
});

/// Resolves a local relative path to an absolute path.
final FutureProviderFamily<String, String> attachmentAbsolutePathProvider =
    FutureProvider.family<String, String>((Ref ref, String relativePath) {
  return ref.watch(attachmentFileServiceProvider).resolveAbsolutePath(relativePath);
});

class OwnerKey {
  const OwnerKey({required this.ownerType, required this.ownerId});

  final String ownerType;
  final String ownerId;

  @override
  bool operator ==(Object other) =>
      other is OwnerKey && other.ownerType == ownerType && other.ownerId == ownerId;

  @override
  int get hashCode => Object.hash(ownerType, ownerId);
}

/// Helper extension to easily construct the provider key from the widget side.
extension WidgetRefOwnerKeyExtension on WidgetRef {
  AsyncValue<List<Attachment>> watchAttachments({
    required String ownerType,
    required String ownerId,
  }) {
    return watch(attachmentsForOwnerProvider(OwnerKey(ownerType: ownerType, ownerId: ownerId)));
  }
}

extension RefOwnerKeyExtension on Ref {
  AsyncValue<List<Attachment>> watchAttachments({
    required String ownerType,
    required String ownerId,
  }) {
    return watch(attachmentsForOwnerProvider(OwnerKey(ownerType: ownerType, ownerId: ownerId)));
  }
}
