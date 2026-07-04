/// Use case: create the `urge_timer_sessions` row the instant a user
/// starts the 90-second timer (plan section 7.7, "Timer flow" step 2).
library;

import '../../../../core/utils/id_generator.dart';
import '../entities/urge_timer_session.dart';
import '../repositories/urge_timer_repository.dart';

class StartUrgeTimerSessionUseCase {
  const StartUrgeTimerSessionUseCase(this._repository);

  final UrgeTimerRepository _repository;

  Future<UrgeTimerSession> call() async {
    await _repository.ensureDefaultGroundingNotes();

    final DateTime now = DateTime.now().toUtc();
    final UrgeTimerSession session = UrgeTimerSession(
      id: IdGenerator.newId(),
      startedAt: now,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.startTimerSession(session);
    return session;
  }
}
