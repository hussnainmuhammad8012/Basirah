/// Data access object for the `attachments` table (plan sections 4.9, 7.13,
/// and 8.3). Allows queries and mutations on image attachment metadata
/// associated with goals, requirements, day plan work logs, cravings,
/// or procrastination events.
library;

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/note_tables.dart';

part 'attachments_dao.g.dart';

@DriftAccessor(tables: <Type>[Attachments])
class AttachmentsDao extends DatabaseAccessor<AppDatabase>
    with _$AttachmentsDaoMixin {
  AttachmentsDao(super.db);

  Stream<List<AttachmentRow>> watchAttachmentsForOwner(
    String ownerType,
    String ownerId,
  ) {
    return (select(attachments)
          ..where((Attachments a) =>
              a.ownerType.equals(ownerType) & a.ownerId.equals(ownerId))
          ..orderBy(<OrderClauseGenerator<Attachments>>[
            (Attachments a) => OrderingTerm.asc(a.createdAt),
          ]))
        .watch();
  }

  Future<List<AttachmentRow>> getAttachmentsForOwner(
    String ownerType,
    String ownerId,
  ) {
    return (select(attachments)
          ..where((Attachments a) =>
              a.ownerType.equals(ownerType) & a.ownerId.equals(ownerId))
          ..orderBy(<OrderClauseGenerator<Attachments>>[
            (Attachments a) => OrderingTerm.asc(a.createdAt),
          ]))
        .get();
  }

  Future<void> insertAttachment(AttachmentsCompanion entry) {
    return into(attachments).insert(entry);
  }

  Future<void> deleteAttachment(String id) {
    return (delete(attachments)..where((Attachments a) => a.id.equals(id))).go();
  }

  Future<void> deleteAttachmentsForOwner(String ownerType, String ownerId) {
    return (delete(attachments)
          ..where((Attachments a) =>
              a.ownerType.equals(ownerType) & a.ownerId.equals(ownerId)))
        .go();
  }
}
