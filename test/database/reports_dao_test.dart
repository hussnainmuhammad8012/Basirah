/// Database tests for [ReportsDao] (plan section 18, "Database tests").
library;

import 'package:basirah/core/database/app_database.dart';
import 'package:basirah/core/database/database_connection.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(openTestConnection());
  });

  tearDown(() async {
    await database.close();
  });

  DateTime t(int minutesFromNow) => DateTime.now().toUtc().add(Duration(minutes: minutesFromNow));

  Future<void> insertGoal(String id) async {
    final DateTime now = t(0);
    await database.into(database.goals).insert(
          GoalsCompanion.insert(id: id, title: 'Goal $id', createdAt: now, updatedAt: now),
        );
  }

  group('report export history', () {
    test('insertReportRecord then watchRecentReports returns it, newest first', () async {
      final DateTime now = t(0);
      await database.reportsDao.insertReportRecord(
        ReportsCompanion.insert(id: 'r1', reportType: 'daily', title: 'Daily report', createdAt: now),
      );
      await database.reportsDao.insertReportRecord(
        ReportsCompanion.insert(
          id: 'r2',
          reportType: 'weekly',
          title: 'Weekly report',
          createdAt: now.add(const Duration(minutes: 1)),
        ),
      );

      final List<ReportRow> rows = await database.reportsDao.watchRecentReports().first;
      expect(rows, hasLength(2));
      expect(rows.first.id, 'r2');
    });

    test('deleteReportRecord removes the row', () async {
      final DateTime now = t(0);
      await database.reportsDao.insertReportRecord(
        ReportsCompanion.insert(id: 'r1', reportType: 'daily', title: 'Daily report', createdAt: now),
      );
      await database.reportsDao.deleteReportRecord('r1');

      final List<ReportRow> rows = await database.reportsDao.watchRecentReports().first;
      expect(rows, isEmpty);
    });
  });

  group('day-scoped queries', () {
    test('getDayTargetsForDay/getWorkEntriesForDay/getDayCommitmentsForDay scope to one day plan', () async {
      final DateTime now = t(0);
      await database.daysDao.insertDayPlan(
        DayPlansCompanion.insert(id: 'day-1', localDate: now, createdAt: now, updatedAt: now),
      );
      await database.daysDao.insertDayPlan(
        DayPlansCompanion.insert(id: 'day-2', localDate: now, createdAt: now, updatedAt: now),
      );
      await database.daysDao.insertDayTarget(
        DayTargetsCompanion.insert(id: 't1', dayPlanId: 'day-1', createdAt: now, updatedAt: now),
      );
      await database.daysDao.insertDayTarget(
        DayTargetsCompanion.insert(id: 't2', dayPlanId: 'day-2', createdAt: now, updatedAt: now),
      );
      await database.daysDao.insertWorkEntry(
        WorkEntriesCompanion.insert(id: 'w1', dayPlanId: 'day-1', createdAt: now, updatedAt: now),
      );
      await database.daysDao.insertDayCommitment(
        DayCommitmentsCompanion.insert(id: 'c1', dayPlanId: 'day-1', title: 'Commit', createdAt: now, updatedAt: now),
      );

      expect(await database.reportsDao.getDayTargetsForDay('day-1'), hasLength(1));
      expect(await database.reportsDao.getWorkEntriesForDay('day-1'), hasLength(1));
      expect(await database.reportsDao.getWorkEntriesForDay('day-2'), isEmpty);
      expect(await database.reportsDao.getDayCommitmentsForDay('day-1'), hasLength(1));
    });

    test('getCravingEventsForDay/getCravingCyclesForDay scope to one day plan', () async {
      final DateTime now = t(0);
      await database.daysDao.insertDayPlan(
        DayPlansCompanion.insert(id: 'day-1', localDate: now, createdAt: now, updatedAt: now),
      );
      await database.urgeLogsDao.insertCravingCycle(
        CravingCyclesCompanion.insert(id: 'cycle-1', dayPlanId: const Value<String?>('day-1'), startedAt: now, createdAt: now, updatedAt: now),
      );
      await database.urgeLogsDao.insertCravingEvent(
        CravingEventsCompanion.insert(
          id: 'e1',
          dayPlanId: const Value<String?>('day-1'),
          occurredAt: now,
          createdAt: now,
          updatedAt: now,
        ),
      );

      expect(await database.reportsDao.getCravingEventsForDay('day-1'), hasLength(1));
      expect(await database.reportsDao.getCravingCyclesForDay('day-1'), hasLength(1));
    });
  });

  group('goal-scoped queries', () {
    test('getWorkEntriesForGoal/getCravingEventsForGoal/getProcrastinationEventsForGoal scope to a goal', () async {
      final DateTime now = t(0);
      await insertGoal('goal-1');
      await insertGoal('goal-2');
      await database.daysDao.insertDayPlan(
        DayPlansCompanion.insert(id: 'day-1', localDate: now, createdAt: now, updatedAt: now),
      );
      await database.daysDao.insertWorkEntry(
        WorkEntriesCompanion.insert(
          id: 'w1',
          dayPlanId: 'day-1',
          goalId: const Value<String?>('goal-1'),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.urgeLogsDao.insertCravingEvent(
        CravingEventsCompanion.insert(
          id: 'e1',
          goalId: const Value<String?>('goal-1'),
          occurredAt: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.urgeLogsDao.insertProcrastinationEvent(
        ProcrastinationEventsCompanion.insert(
          id: 'p1',
          goalId: const Value<String?>('goal-1'),
          startedAt: now,
          createdAt: now,
          updatedAt: now,
        ),
      );

      expect(await database.reportsDao.getWorkEntriesForGoal('goal-1'), hasLength(1));
      expect(await database.reportsDao.getWorkEntriesForGoal('goal-2'), isEmpty);
      expect(await database.reportsDao.getCravingEventsForGoal('goal-1'), hasLength(1));
      expect(await database.reportsDao.getProcrastinationEventsForGoal('goal-1'), hasLength(1));
    });
  });

  group('date-range-scoped queries', () {
    test('getDayPlansInRange excludes plans outside [start, end)', () async {
      final DateTime start = DateTime(2030, 1, 1);
      final DateTime end = DateTime(2030, 1, 8);
      final DateTime now = t(0);
      await database.daysDao.insertDayPlan(
        DayPlansCompanion.insert(id: 'before', localDate: DateTime(2029, 12, 31), createdAt: now, updatedAt: now),
      );
      await database.daysDao.insertDayPlan(
        DayPlansCompanion.insert(id: 'inside', localDate: DateTime(2030, 1, 3), createdAt: now, updatedAt: now),
      );
      await database.daysDao.insertDayPlan(
        DayPlansCompanion.insert(id: 'after', localDate: DateTime(2030, 1, 8), createdAt: now, updatedAt: now),
      );

      final List<DayPlanRow> rows = await database.reportsDao.getDayPlansInRange(start, end);
      expect(rows.map((DayPlanRow r) => r.id), <String>['inside']);
    });

    test('getCravingEventsInRange and getProcrastinationEventsInRange filter by their own timestamp', () async {
      final DateTime start = DateTime(2030, 1, 1);
      final DateTime end = DateTime(2030, 1, 8);
      final DateTime now = t(0);
      await database.urgeLogsDao.insertCravingEvent(
        CravingEventsCompanion.insert(id: 'before', occurredAt: DateTime(2029, 12, 1), createdAt: now, updatedAt: now),
      );
      await database.urgeLogsDao.insertCravingEvent(
        CravingEventsCompanion.insert(id: 'inside', occurredAt: DateTime(2030, 1, 5), createdAt: now, updatedAt: now),
      );
      await database.urgeLogsDao.insertProcrastinationEvent(
        ProcrastinationEventsCompanion.insert(id: 'inside-p', startedAt: DateTime(2030, 1, 5), createdAt: now, updatedAt: now),
      );

      final cravingRows = await database.reportsDao.getCravingEventsInRange(start, end);
      expect(cravingRows.map((r) => r.id), <String>['inside']);

      final procrastinationRows = await database.reportsDao.getProcrastinationEventsInRange(start, end);
      expect(procrastinationRows.map((r) => r.id), <String>['inside-p']);
    });
  });
}
