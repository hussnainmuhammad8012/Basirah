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
import 'tables/day_to_day_tasks_table.dart';

import 'daos/goals_dao.dart';
import 'daos/requirements_dao.dart';
import 'daos/app_settings_dao.dart';
import 'daos/days_dao.dart';
import 'daos/urge_logs_dao.dart';
import 'daos/metrics_dao.dart';
import 'daos/reports_dao.dart';
import 'daos/backup_history_dao.dart';
import 'daos/attachments_dao.dart';
import 'daos/day_to_day_tasks_dao.dart';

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
    DayToDayTasks,
    DayToDayTaskAssignments,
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
    DayToDayTasksDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Current schema version. See docs/local/module_docs/database.md for the
  /// full version history before changing this number.
  ///
  /// v1 -> initial schema covering all MVP+ tables.
  /// v2 -> introduces day_to_day_tasks and day_to_day_task_assignments.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.createTable(dayToDayTasks);
            await m.createTable(dayToDayTaskAssignments);
          }
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
