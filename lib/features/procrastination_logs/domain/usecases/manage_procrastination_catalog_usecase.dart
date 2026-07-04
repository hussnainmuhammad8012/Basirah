/// Use case: create, edit, and retire procrastination catalog items (plan
/// section 7.9, "Procrastination catalog fields").
library;

import '../../../../core/utils/id_generator.dart';
import '../entities/procrastination_catalog_item.dart';
import '../repositories/procrastination_logs_repository.dart';

class ManageProcrastinationCatalogUseCase {
  const ManageProcrastinationCatalogUseCase(this._repository);

  final ProcrastinationLogsRepository _repository;

  Future<void> add({
    required String name,
    String? description,
    String? commonCause,
    String? suggestedFix,
  }) async {
    final DateTime now = DateTime.now().toUtc();
    await _repository.addProcrastinationCatalogItem(
      ProcrastinationCatalogItem(
        id: IdGenerator.newId(),
        name: name.trim(),
        description: description,
        commonCause: commonCause,
        suggestedFix: suggestedFix,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> update(
    ProcrastinationCatalogItem item, {
    required String name,
    String? description,
    String? commonCause,
    String? suggestedFix,
  }) async {
    await _repository.updateProcrastinationCatalogItem(
      item.copyWith(
        name: name.trim(),
        description: description,
        commonCause: commonCause,
        suggestedFix: suggestedFix,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> retire(String id) => _repository.softDeleteProcrastinationCatalogItem(id);
}
