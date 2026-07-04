/// Repository contract for the 90-second urge timer: grounding notes and
/// timer sessions (plan section 7.7).
library;

import '../entities/grounding_note.dart';
import '../entities/urge_timer_session.dart';

abstract class UrgeTimerRepository {
  Stream<List<GroundingNote>> watchActiveGroundingNotes();

  Stream<List<GroundingNote>> watchAllGroundingNotes();

  /// Inserts the built-in default grounding notes if none exist yet, so
  /// the timer always has at least one note to show.
  Future<void> ensureDefaultGroundingNotes();

  Future<void> addGroundingNote(GroundingNote note);

  Future<void> updateGroundingNote(GroundingNote note);

  Future<void> deleteGroundingNote(String id);

  Future<void> startTimerSession(UrgeTimerSession session);

  Future<void> updateTimerSession(UrgeTimerSession session);

  Stream<List<UrgeTimerSession>> watchRecentTimerSessions({int limit});
}
