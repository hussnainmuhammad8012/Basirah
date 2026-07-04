/// Defines the encrypted Drift database for Basirah.
///
/// This file owns table registration, the DAO list, and the migration
/// strategy. Feature code should access data through DAOs/repositories
/// instead of importing tables directly into widgets (see plan section 5.2,
/// "Dependency Direction").
///
/// Schema version history is documented in
/// docs/local/module_docs/database.md. Every schema change must update that
/// file per plan section 8.2.
library;

import 'package:drift/drift.dart';

import 'tables/goals_table.dart';
import 'tables/requirements_table.dart';
import 'tables/day_tables.dart';
import 'tables/urge_tables.dart';
import 'tables/note_tables.dart';
import 'tables/backup_tables.dart';

import 'daos/goals_dao.dart';
import 'daos/requirements_dao.dart';
import 'daos/app_settings_dao.dart';
import 'daos/days_dao.dart';
import 'daos/urge_logs_dao.dart';
import 'daos/metrics_dao.dart';
import 'daos/reports_dao.dart';
import 'daos/backup_history_dao.dart';
import 'daos/attachments_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: <Type>[
    Goals,
    Requirements,
    DayPlans,
    DayTargets,
    DayCommitments,
    WorkEntries,
    GroundingNotes,
    UrgeTimerSessions,
    CravingCatalog,
    CycleGroups,
    CravingCycles,
    CravingEvents,
    ProcrastinationCatalog,
    ProcrastinationCycles,
    ProcrastinationEvents,
    Attachments,
    Reports,
    BackupHistory,
    AppSettings,
  ],
  daos: <Type>[
    GoalsDao,
    RequirementsDao,
    AppSettingsDao,
    DaysDao,
    UrgeLogsDao,
    MetricsDao,
    ReportsDao,
    BackupHistoryDao,
    AttachmentsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Current schema version. See docs/local/module_docs/database.md for the
  /// full version history before changing this number.
  ///
  /// v1 -> initial schema covering all MVP+ tables described in plan
  ///       section 8.3 (goals, requirements, day planning, urge timer,
  ///       craving/procrastination catalogs+cycles+events, cycle groups,
  ///       attachments, reports, backup history, app settings).
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          // No migrations yet: v1 is the initial released schema.
          // Future versions must add explicit `if (from < N) { ... }`
          // steps here, each documented in
          // docs/local/module_docs/database.md, per plan section 8.2.
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
