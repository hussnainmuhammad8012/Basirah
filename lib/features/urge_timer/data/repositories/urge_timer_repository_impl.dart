/// Drift-backed implementation of [UrgeTimerRepository].
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/urge_logs_dao.dart';
import '../../../../core/utils/id_generator.dart';
import '../../domain/entities/grounding_note.dart';
import '../../domain/entities/urge_timer_session.dart';
import '../../domain/repositories/urge_timer_repository.dart';
import '../mappers/grounding_note_mapper.dart';
import '../mappers/urge_timer_session_mapper.dart';

/// Default grounding notes shown the first time a user opens the timer,
/// per plan section 7.7 examples. The user can edit or remove these.
const List<String> defaultGroundingNoteBodies = <String>[
  'This is only a wave. Let it pass.',
  'Do not negotiate inside the first 90 seconds.',
  'Observe the thought. Do not become it.',
];

class UrgeTimerRepositoryImpl implements UrgeTimerRepository {
  const UrgeTimerRepositoryImpl(this._dao);

  final UrgeLogsDao _dao;

  @override
  Stream<List<GroundingNote>> watchActiveGroundingNotes() {
    return _dao
        .watchActiveGroundingNotes()
        .map((List<GroundingNoteRow> rows) => rows.map(GroundingNoteMapper.fromRow).toList(growable: false));
  }

  @override
  Stream<List<GroundingNote>> watchAllGroundingNotes() {
    return _dao
        .watchAllGroundingNotes()
        .map((List<GroundingNoteRow> rows) => rows.map(GroundingNoteMapper.fromRow).toList(growable: false));
  }

  @override
  Future<void> ensureDefaultGroundingNotes() async {
    final int count = await _dao.countGroundingNotes();
    if (count > 0) {
      return;
    }
    final DateTime now = DateTime.now().toUtc();
    for (int i = 0; i < defaultGroundingNoteBodies.length; i++) {
      await _dao.insertGroundingNote(
        GroundingNotesCompanion.insert(
          id: IdGenerator.newId(),
          body: defaultGroundingNoteBodies[i],
          sortOrder: Value<int>(i),
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
  }

  @override
  Future<void> addGroundingNote(GroundingNote note) {
    return _dao.insertGroundingNote(GroundingNoteMapper.toCompanion(note));
  }

  @override
  Future<void> updateGroundingNote(GroundingNote note) {
    return _dao.updateGroundingNote(GroundingNoteMapper.toCompanion(note));
  }

  @override
  Future<void> deleteGroundingNote(String id) {
    return _dao.deleteGroundingNote(id);
  }

  @override
  Future<void> startTimerSession(UrgeTimerSession session) {
    return _dao.insertTimerSession(UrgeTimerSessionMapper.toCompanion(session));
  }

  @override
  Future<void> updateTimerSession(UrgeTimerSession session) {
    return _dao.updateTimerSession(UrgeTimerSessionMapper.toCompanion(session));
  }

  @override
  Stream<List<UrgeTimerSession>> watchRecentTimerSessions({int limit = 20}) {
    return _dao
        .watchRecentTimerSessions(limit: limit)
        .map((List<UrgeTimerSessionRow> rows) => rows.map(UrgeTimerSessionMapper.fromRow).toList(growable: false));
  }
}
