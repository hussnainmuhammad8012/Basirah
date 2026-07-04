/// Drift-backed implementation of [AttachmentsRepository].
library;

import '../../../../core/database/daos/attachments_dao.dart';
import '../../domain/entities/attachment.dart';
import '../../domain/repositories/attachments_repository.dart';
import '../mappers/attachment_mapper.dart';

class AttachmentsRepositoryImpl implements AttachmentsRepository {
  const AttachmentsRepositoryImpl(this._dao);

  final AttachmentsDao _dao;

  @override
  Stream<List<Attachment>> watchAttachmentsForOwner(String ownerType, String ownerId) {
    return _dao.watchAttachmentsForOwner(ownerType, ownerId).map(
          (rows) => rows.map(AttachmentMapper.fromRow).toList(growable: false),
        );
  }

  @override
  Future<List<Attachment>> getAttachmentsForOwner(String ownerType, String ownerId) async {
    final rows = await _dao.getAttachmentsForOwner(ownerType, ownerId);
    return rows.map(AttachmentMapper.fromRow).toList(growable: false);
  }

  @override
  Future<void> saveAttachment(Attachment attachment) {
    return _dao.insertAttachment(AttachmentMapper.toCompanion(attachment));
  }

  @override
  Future<void> deleteAttachment(String id) {
    return _dao.deleteAttachment(id);
  }

  @override
  Future<void> deleteAttachmentsForOwner(String ownerType, String ownerId) {
    return _dao.deleteAttachmentsForOwner(ownerType, ownerId);
  }
}
