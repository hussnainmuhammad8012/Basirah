/// Data access object for the `requirements` table.
///
/// Requirements support unlimited nesting via `parentRequirementId`.
/// Queries here return flat lists; building the tree structure is a domain
/// concern handled by `features/requirements`.
library;

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/requirements_table.dart';

part 'requirements_dao.g.dart';

@DriftAccessor(tables: <Type>[Requirements])
class RequirementsDao extends DatabaseAccessor<AppDatabase>
    with _$RequirementsDaoMixin {
  RequirementsDao(super.db);

  /// Watches all non-deleted requirements for a goal (flat list, all
  /// nesting levels included).
  Stream<List<RequirementRow>> watchRequirementsForGoal(String goalId) {
    return (select(requirements)
          ..where((Requirements r) => r.goalId.equals(goalId) & r.deletedAt.isNull())
          ..orderBy(<OrderClauseGenerator<Requirements>>[
            (Requirements r) => OrderingTerm.asc(r.sortOrder),
          ]))
        .watch();
  }

  /// Watches every non-deleted requirement across all goals, used by the
  /// metrics dashboard's "Requirement resistance" ranking (plan section
  /// 7.11, "Dashboard sections").
  Stream<List<RequirementRow>> watchAllRequirements() {
    return (select(requirements)..where((Requirements r) => r.deletedAt.isNull())).watch();
  }

  Stream<List<RequirementRow>> watchChildRequirements(String parentRequirementId) {
    return (select(requirements)
          ..where((Requirements r) =>
              r.parentRequirementId.equals(parentRequirementId) & r.deletedAt.isNull())
          ..orderBy(<OrderClauseGenerator<Requirements>>[
            (Requirements r) => OrderingTerm.asc(r.sortOrder),
          ]))
        .watch();
  }

  Stream<RequirementRow?> watchRequirementById(String id) {
    return (select(requirements)..where((Requirements r) => r.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<RequirementRow?> getRequirementById(String id) {
    return (select(requirements)..where((Requirements r) => r.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertRequirement(RequirementsCompanion entry) =>
      into(requirements).insert(entry);

  Future<bool> updateRequirement(RequirementsCompanion entry) =>
      update(requirements).replace(entry);

  Future<void> softDeleteRequirement(String id, DateTime deletedAt) {
    return (update(requirements)..where((Requirements r) => r.id.equals(id))).write(
      RequirementsCompanion(
        deletedAt: Value<DateTime?>(deletedAt),
        updatedAt: Value<DateTime>(deletedAt),
      ),
    );
  }

  Future<void> hardDeleteRequirement(String id) {
    return (delete(requirements)..where((Requirements r) => r.id.equals(id))).go();
  }
}
