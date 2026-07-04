/// Maps between the `attachments` Drift row and the `Attachment` domain entity.
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/attachment.dart';

abstract final class AttachmentMapper {
  static Attachment fromRow(AttachmentRow row) {
    return Attachment(
      id: row.id,
      ownerType: row.ownerType,
      ownerId: row.ownerId,
      fileName: row.fileName,
      relativePath: row.relativePath,
      mimeType: row.mimeType,
      fileSizeBytes: row.fileSizeBytes,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static AttachmentsCompanion toCompanion(Attachment attachment) {
    return AttachmentsCompanion(
      id: Value<String>(attachment.id),
      ownerType: Value<String>(attachment.ownerType),
      ownerId: Value<String>(attachment.ownerId),
      fileName: Value<String>(attachment.fileName),
      relativePath: Value<String>(attachment.relativePath),
      mimeType: Value<String?>(attachment.mimeType),
      fileSizeBytes: Value<int?>(attachment.fileSizeBytes),
      createdAt: Value<DateTime>(attachment.createdAt),
      updatedAt: Value<DateTime>(attachment.updatedAt),
    );
  }
}
