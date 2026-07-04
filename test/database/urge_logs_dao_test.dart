/// Database tests for the 90-second timer, craving logs, procrastination
/// logs, and cycle groups tables (plan section 18, "Database tests").
library;

import 'package:basirah/core/database/app_database.dart';
import 'package:basirah/core/database/database_connection.dart';
import 'package:basirah/core/database/tables/urge_tables.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(openTestConnection());
  });

  tearDown(() async {
    await database.close();
  });

  DateTime now() => DateTime.now().toUtc();

  group('grounding notes', () {
    test('inserts and watches active grounding notes ordered by sort order', () async {
      final DateTime t = now();
      await database.urgeLogsDao.insertGroundingNote(
        GroundingNotesCompanion.insert(
          id: 'note-2',
          body: 'Second note',
          sortOrder: const Value<int>(1),
          createdAt: t,
          updatedAt: t,
        ),
      );
      await database.urgeLogsDao.insertGroundingNote(
        GroundingNotesCompanion.insert(
          id: 'note-1',
          body: 'First note',
          sortOrder: const Value<int>(0),
          createdAt: t,
          updatedAt: t,
        ),
      );

      final List<GroundingNoteRow> notes = await database.urgeLogsDao.watchActiveGroundingNotes().first;
      expect(notes, hasLength(2));
      expect(notes.first.id, 'note-1');
      expect(await database.urgeLogsDao.countGroundingNotes(), 2);
    });

    test('inactive grounding notes are excluded from the active stream', () async {
      final DateTime t = now();
      await database.urgeLogsDao.insertGroundingNote(
        GroundingNotesCompanion.insert(id: 'note-1', body: 'Active', createdAt: t, updatedAt: t),
      );
      await database.urgeLogsDao.insertGroundingNote(
        GroundingNotesCompanion.insert(
          id: 'note-2',
          body: 'Inactive',
          isActive: const Value<bool>(false),
          createdAt: t,
          updatedAt: t,
        ),
      );

      final List<GroundingNoteRow> active = await database.urgeLogsDao.watchActiveGroundingNotes().first;
      expect(active, hasLength(1));
      expect(active.single.id, 'note-1');
      expect(await database.urgeLogsDao.countGroundingNotes(), 2);
    });
  });

  group('urge timer sessions', () {
    test('inserts a timer session and reads it back in recent sessions', () async {
      final DateTime t = now();
      await database.urgeLogsDao.insertTimerSession(
        UrgeTimerSessionsCompanion.insert(id: 'session-1', startedAt: t, createdAt: t, updatedAt: t),
      );

      final List<UrgeTimerSessionRow> sessions =
          await database.urgeLogsDao.watchRecentTimerSessions().first;
      expect(sessions, hasLength(1));
      expect(sessions.single.wasCompleted, isFalse);
      expect(sessions.single.outcome, UrgeOutcomeValues.unknown);
    });

    test('updates a timer session with completion details', () async {
      final DateTime t = now();
      await database.urgeLogsDao.insertTimerSession(
        UrgeTimerSessionsCompanion.insert(id: 'session-1', startedAt: t, createdAt: t, updatedAt: t),
      );

      await database.urgeLogsDao.updateTimerSession(
        UrgeTimerSessionsCompanion(
          id: const Value<String>('session-1'),
          startedAt: Value<DateTime>(t),
          endedAt: Value<DateTime?>(t.add(const Duration(seconds: 90))),
          wasCompleted: const Value<bool>(true),
          completedDurationSeconds: const Value<int?>(90),
          outcome: const Value<String>(UrgeOutcomeValues.survived),
          createdAt: Value<DateTime>(t),
          updatedAt: Value<DateTime>(t),
        ),
      );

      final UrgeTimerSessionRow session =
          (await database.urgeLogsDao.watchRecentTimerSessions().first).single;
      expect(session.wasCompleted, isTrue);
      expect(session.completedDurationSeconds, 90);
      expect(session.outcome, UrgeOutcomeValues.survived);
    });
  });

  group('craving catalog, cycles, and events', () {
    Future<void> insertCatalog(String id, String name) async {
      final DateTime t = now();
      await database.urgeLogsDao.insertCravingCatalog(
        CravingCatalogCompanion.insert(id: id, name: name, createdAt: t, updatedAt: t),
      );
    }

    test('soft-deleted catalog items are excluded from the active stream', () async {
      await insertCatalog('craving-1', 'Sugar');
      await insertCatalog('craving-2', 'Social media');
      await database.urgeLogsDao.softDeleteCravingCatalog('craving-2', now());

      final List<CravingCatalogRow> active = await database.urgeLogsDao.watchActiveCravingCatalog().first;
      expect(active, hasLength(1));
      expect(active.single.id, 'craving-1');
    });

    test('creates a craving cycle and finds it as the active cycle for its catalog item', () async {
      await insertCatalog('craving-1', 'Sugar');
      final DateTime t = now();
      await database.urgeLogsDao.insertCravingCycle(
        CravingCyclesCompanion.insert(
          id: 'cycle-1',
          primaryCravingCatalogId: const Value<String?>('craving-1'),
          startedAt: t,
          createdAt: t,
          updatedAt: t,
        ),
      );

      final CravingCycleRow? found = await database.urgeLogsDao.findActiveCycleForCatalog('craving-1');
      expect(found, isNotNull);
      expect(found!.id, 'cycle-1');
      expect(found.status, CycleStatusValues.active);
    });

    test('a resolved cycle is no longer returned as the active cycle', () async {
      await insertCatalog('craving-1', 'Sugar');
      final DateTime t = now();
      await database.urgeLogsDao.insertCravingCycle(
        CravingCyclesCompanion.insert(
          id: 'cycle-1',
          primaryCravingCatalogId: const Value<String?>('craving-1'),
          startedAt: t,
          createdAt: t,
          updatedAt: t,
        ),
      );
      await database.urgeLogsDao.updateCravingCycle(
        CravingCyclesCompanion(
          id: const Value<String>('cycle-1'),
          primaryCravingCatalogId: const Value<String?>('craving-1'),
          startedAt: Value<DateTime>(t),
          status: const Value<String>(CycleStatusValues.resolved),
          createdAt: Value<DateTime>(t),
          updatedAt: Value<DateTime>(t),
        ),
      );

      final CravingCycleRow? found = await database.urgeLogsDao.findActiveCycleForCatalog('craving-1');
      expect(found, isNull);
    });

    test('inserts several craving events into a cycle and reads them back in order', () async {
      await insertCatalog('craving-1', 'Sugar');
      final DateTime t = now();
      await database.urgeLogsDao.insertCravingCycle(
        CravingCyclesCompanion.insert(
          id: 'cycle-1',
          primaryCravingCatalogId: const Value<String?>('craving-1'),
          startedAt: t,
          createdAt: t,
          updatedAt: t,
        ),
      );

      for (int i = 1; i <= 3; i++) {
        await database.urgeLogsDao.insertCravingEvent(
          CravingEventsCompanion.insert(
            id: 'event-$i',
            cravingCatalogId: const Value<String?>('craving-1'),
            cravingCycleId: const Value<String?>('cycle-1'),
            occurredAt: t.add(Duration(minutes: i)),
            sequenceInCycle: Value<int?>(i),
            createdAt: t,
            updatedAt: t,
          ),
        );
      }

      final List<CravingEventRow> events = await database.urgeLogsDao.getEventsForCycle('cycle-1');
      expect(events, hasLength(3));
      expect(events.map((CravingEventRow e) => e.sequenceInCycle), <int>[1, 2, 3]);

      final CravingEventRow? last = await database.urgeLogsDao.getLastEventForCycle('cycle-1');
      expect(last?.id, 'event-3');
    });

    test('deleting a craving catalog item sets craving_events.craving_catalog_id to null', () async {
      await insertCatalog('craving-1', 'Sugar');
      final DateTime t = now();
      await database.urgeLogsDao.insertCravingEvent(
        CravingEventsCompanion.insert(
          id: 'event-1',
          cravingCatalogId: const Value<String?>('craving-1'),
          occurredAt: t,
          createdAt: t,
          updatedAt: t,
        ),
      );

      await (database.delete(database.cravingCatalog)
            ..where((CravingCatalog c) => c.id.equals('craving-1')))
          .go();

      final CravingEventRow event = (await database.select(database.cravingEvents).get()).single;
      expect(event.cravingCatalogId, isNull);
    });
  });

  group('procrastination catalog, cycles, and events', () {
    Future<void> insertCatalog(String id, String name) async {
      final DateTime t = now();
      await database.urgeLogsDao.insertProcrastinationCatalog(
        ProcrastinationCatalogCompanion.insert(id: id, name: name, createdAt: t, updatedAt: t),
      );
    }

    Future<void> insertGoal(String id) async {
      final DateTime t = now();
      await database.into(database.goals).insert(
            GoalsCompanion.insert(id: id, title: 'Test goal', createdAt: t, updatedAt: t),
          );
    }

    Future<void> insertRequirement(String id, String goalId) async {
      final DateTime t = now();
      await database.into(database.requirements).insert(
            RequirementsCompanion.insert(
              id: id,
              goalId: Value<String?>(goalId),
              title: 'Test requirement',
              createdAt: t,
              updatedAt: t,
            ),
          );
    }

    test('soft-deleted catalog items are excluded from the active stream', () async {
      await insertCatalog('proc-1', 'Avoiding hard tasks');
      await insertCatalog('proc-2', 'Perfectionism');
      await database.urgeLogsDao.softDeleteProcrastinationCatalog('proc-2', now());

      final List<ProcrastinationCatalogRow> active =
          await database.urgeLogsDao.watchActiveProcrastinationCatalog().first;
      expect(active, hasLength(1));
      expect(active.single.id, 'proc-1');
    });

    test('finds the active cycle for a goal/requirement owner combination', () async {
      await insertGoal('goal-1');
      await insertGoal('goal-2');
      await insertRequirement('req-1', 'goal-1');
      final DateTime t = now();
      await database.urgeLogsDao.insertProcrastinationCycle(
        ProcrastinationCyclesCompanion.insert(
          id: 'cycle-1',
          goalId: const Value<String?>('goal-1'),
          requirementId: const Value<String?>('req-1'),
          startedAt: t,
          createdAt: t,
          updatedAt: t,
        ),
      );

      final ProcrastinationCycleRow? found = await database.urgeLogsDao
          .findActiveCycleForOwner(goalId: 'goal-1', requirementId: 'req-1');
      expect(found, isNotNull);
      expect(found!.id, 'cycle-1');

      final ProcrastinationCycleRow? notFound =
          await database.urgeLogsDao.findActiveCycleForOwner(goalId: 'goal-2');
      expect(notFound, isNull);
    });

    test('inserts several procrastination events into a cycle and reads them back in order', () async {
      await insertGoal('goal-1');
      final DateTime t = now();
      await database.urgeLogsDao.insertProcrastinationCycle(
        ProcrastinationCyclesCompanion.insert(
          id: 'cycle-1',
          goalId: const Value<String?>('goal-1'),
          startedAt: t,
          createdAt: t,
          updatedAt: t,
        ),
      );

      for (int i = 1; i <= 2; i++) {
        await database.urgeLogsDao.insertProcrastinationEvent(
          ProcrastinationEventsCompanion.insert(
            id: 'event-$i',
            procrastinationCycleId: const Value<String?>('cycle-1'),
            goalId: const Value<String?>('goal-1'),
            startedAt: t.add(Duration(minutes: i)),
            sequenceInCycle: Value<int?>(i),
            createdAt: t,
            updatedAt: t,
          ),
        );
      }

      final List<ProcrastinationEventRow> events =
          await database.urgeLogsDao.getEventsForProcrastinationCycle('cycle-1');
      expect(events, hasLength(2));

      final ProcrastinationEventRow? last =
          await database.urgeLogsDao.getLastEventForProcrastinationCycle('cycle-1');
      expect(last?.id, 'event-2');
    });
  });

  group('cycle groups', () {
    test('creates a cycle group and links a craving cycle to it', () async {
      final DateTime t = now();
      await database.urgeLogsDao.insertCycleGroup(
        CycleGroupsCompanion.insert(id: 'group-1', name: 'Evening dopamine loop', createdAt: t, updatedAt: t),
      );
      await database.urgeLogsDao.insertCravingCycle(
        CravingCyclesCompanion.insert(
          id: 'cycle-1',
          cycleGroupId: const Value<String?>('group-1'),
          startedAt: t,
          createdAt: t,
          updatedAt: t,
        ),
      );

      final CravingCycleRow? cycle = await database.urgeLogsDao.getCravingCycleById('cycle-1');
      expect(cycle?.cycleGroupId, 'group-1');

      final List<CycleGroupRow> groups = await database.urgeLogsDao.watchActiveCycleGroups().first;
      expect(groups, hasLength(1));
    });

    test('deleting a cycle group sets linked cycles.cycle_group_id to null', () async {
      final DateTime t = now();
      await database.urgeLogsDao.insertCycleGroup(
        CycleGroupsCompanion.insert(id: 'group-1', name: 'Evening dopamine loop', createdAt: t, updatedAt: t),
      );
      await database.urgeLogsDao.insertCravingCycle(
        CravingCyclesCompanion.insert(
          id: 'cycle-1',
          cycleGroupId: const Value<String?>('group-1'),
          startedAt: t,
          createdAt: t,
          updatedAt: t,
        ),
      );

      await (database.delete(database.cycleGroups)..where((CycleGroups g) => g.id.equals('group-1'))).go();

      final CravingCycleRow? cycle = await database.urgeLogsDao.getCravingCycleById('cycle-1');
      expect(cycle?.cycleGroupId, isNull);
    });

    test('soft-deleted cycle groups are excluded from the active stream', () async {
      final DateTime t = now();
      await database.urgeLogsDao.insertCycleGroup(
        CycleGroupsCompanion.insert(id: 'group-1', name: 'Group A', createdAt: t, updatedAt: t),
      );
      await database.urgeLogsDao.softDeleteCycleGroup('group-1', t);

      final List<CycleGroupRow> groups = await database.urgeLogsDao.watchActiveCycleGroups().first;
      expect(groups, isEmpty);
    });
  });
}
