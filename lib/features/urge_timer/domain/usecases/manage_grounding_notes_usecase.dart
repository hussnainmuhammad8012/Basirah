/// Use case: add, edit, and remove grounding notes shown during the timer
/// (plan section 7.7, "Grounding notes": "The app should allow multiple
/// custom notes").
library;

import '../../../../core/utils/id_generator.dart';
import '../entities/grounding_note.dart';
import '../repositories/urge_timer_repository.dart';

class ManageGroundingNotesUseCase {
  const ManageGroundingNotesUseCase(this._repository);

  final UrgeTimerRepository _repository;

  Future<void> add({required String body, String? title, int sortOrder = 0}) async {
    final DateTime now = DateTime.now().toUtc();
    await _repository.addGroundingNote(
      GroundingNote(
        id: IdGenerator.newId(),
        title: title,
        body: body,
        sortOrder: sortOrder,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> update(GroundingNote note, {required String body, String? title}) async {
    await _repository.updateGroundingNote(
      note.copyWith(title: title, body: body, updatedAt: DateTime.now().toUtc()),
    );
  }

  Future<void> setActive(GroundingNote note, bool isActive) async {
    await _repository.updateGroundingNote(
      note.copyWith(isActive: isActive, updatedAt: DateTime.now().toUtc()),
    );
  }

  Future<void> delete(String id) => _repository.deleteGroundingNote(id);
}
