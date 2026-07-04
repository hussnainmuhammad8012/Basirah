/// Use case: create, edit, and retire craving catalog items (plan section
/// 7.8, "Craving catalog fields").
library;

import '../../../../core/utils/id_generator.dart';
import '../entities/craving_catalog_item.dart';
import '../repositories/craving_logs_repository.dart';

class ManageCravingCatalogUseCase {
  const ManageCravingCatalogUseCase(this._repository);

  final CravingLogsRepository _repository;

  Future<void> add({
    required String name,
    String? explanation,
    String? category,
    String? defaultCopingNote,
  }) async {
    final DateTime now = DateTime.now().toUtc();
    await _repository.addCravingCatalogItem(
      CravingCatalogItem(
        id: IdGenerator.newId(),
        name: name.trim(),
        explanation: explanation,
        category: category,
        defaultCopingNote: defaultCopingNote,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> update(
    CravingCatalogItem item, {
    required String name,
    String? explanation,
    String? category,
    String? defaultCopingNote,
  }) async {
    await _repository.updateCravingCatalogItem(
      item.copyWith(
        name: name.trim(),
        explanation: explanation,
        category: category,
        defaultCopingNote: defaultCopingNote,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> retire(String id) => _repository.softDeleteCravingCatalogItem(id);
}
