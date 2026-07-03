/// Data access object for the `goals` table.
///
/// Exposes reactive streams and CRUD operations used by
/// `features/goals/data/repositories`. Soft delete is used for goals
/// (plan section 8.2, "Data integrity rules"): deleting a goal sets
/// `deletedAt` rather than removing the row, so historical craving and
/// procrastination evidence linked to it stays intact.
library;

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/goals_table.dart';

part 'goals_dao.g.dart';

@DriftAccessor(tables: <Type>[Goals])
class GoalsDao extends DatabaseAccessor<AppDatabase> with _$GoalsDaoMixin {
  GoalsDao(super.db);

  /// Watches all non-deleted goals ordered by sort order then creation.
  Stream<List<GoalRow>> watchAllGoals() {
    return (select(goals)
          ..where((Goals g) => g.deletedAt.isNull())
          ..orderBy(<OrderClauseGenerator<Goals>>[
            (Goals g) => OrderingTerm.asc(g.sortOrder),
            (Goals g) => OrderingTerm.desc(g.createdAt),
          ]))
        .watch();
  }

  Stream<GoalRow?> watchGoalById(String id) {
    return (select(goals)..where((Goals g) => g.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<GoalRow?> getGoalById(String id) {
    return (select(goals)..where((Goals g) => g.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertGoal(GoalsCompanion entry) => into(goals).insert(entry);

  Future<bool> updateGoal(GoalsCompanion entry) => update(goals).replace(entry);

  /// Soft-deletes a goal by setting `deletedAt`.
  Future<void> softDeleteGoal(String id, DateTime deletedAt) {
    return (update(goals)..where((Goals g) => g.id.equals(id))).write(
      GoalsCompanion(deletedAt: Value<DateTime?>(deletedAt), updatedAt: Value<DateTime>(deletedAt)),
    );
  }

  /// Permanently deletes a goal row (used only by explicit "delete all
  /// data" / "delete one goal permanently" settings flows).
  Future<void> hardDeleteGoal(String id) {
    return (delete(goals)..where((Goals g) => g.id.equals(id))).go();
  }
}
