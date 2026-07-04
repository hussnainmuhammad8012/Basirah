/// Maps between the `grounding_notes` Drift row and the [GroundingNote]
/// domain entity.
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/grounding_note.dart';

abstract final class GroundingNoteMapper {
  static GroundingNote fromRow(GroundingNoteRow row) {
    return GroundingNote(
      id: row.id,
      title: row.title,
      body: row.body,
      isActive: row.isActive,
      sortOrder: row.sortOrder,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static GroundingNotesCompanion toCompanion(GroundingNote note) {
    return GroundingNotesCompanion(
      id: Value<String>(note.id),
      title: Value<String?>(note.title),
      body: Value<String>(note.body),
      isActive: Value<bool>(note.isActive),
      sortOrder: Value<int>(note.sortOrder),
      createdAt: Value<DateTime>(note.createdAt),
      updatedAt: Value<DateTime>(note.updatedAt),
    );
  }
}
