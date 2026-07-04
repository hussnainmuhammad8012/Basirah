/// Repository contract for managing image attachments.
library;

import '../../domain/entities/attachment.dart';

abstract interface class AttachmentsRepository {
  Stream<List<Attachment>> watchAttachmentsForOwner(String ownerType, String ownerId);
  Future<List<Attachment>> getAttachmentsForOwner(String ownerType, String ownerId);
  Future<void> saveAttachment(Attachment attachment);
  Future<void> deleteAttachment(String id);
  Future<void> deleteAttachmentsForOwner(String ownerType, String ownerId);
}
