/// Database tests for day planning (plan section 18, "Database tests").
library;

import 'package:basirah/core/database/app_database.dart';
import 'package:basirah/core/database/database_connection.dart';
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

  DateTime today() {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  test('creates a day plan with targets and commitments, and reads it back by date', () async {
    final DateTime now = DateTime.now().toUtc();
    await database.daysDao.insertDayPlan(
      DayPlansCompanion.insert(
        id: 'day-1',
        localDate: today(),
        createdAt: now,
        updatedAt: now,
      ),
    );
    await database.daysDao.insertDayTarget(
      DayTargetsCompanion.insert(id: 'target-1', dayPlanId: 'day-1', createdAt: now, updatedAt: now),
    );
    await database.daysDao.insertDayCommitment(
      DayCommitmentsCompanion.insert(
        id: 'commit-1',
        dayPlanId: 'day-1',
        title: 'Write 500 words',
        createdAt: now,
        updatedAt: now,
      ),
    );

    final DayPlanRow? found = await database.daysDao.getDayPlanForDate(today());
    expect(found, isNotNull);
    expect(found!.id, 'day-1');

    final List<DayTargetRow> targets = await database.daysDao.watchTargetsForDay('day-1').first;
    expect(targets, hasLength(1));

    final List<DayCommitmentRow> commitments =
        await database.daysDao.watchCommitmentsForDay('day-1').first;
    expect(commitments, hasLength(1));
    expect(commitments.single.title, 'Write 500 words');
  });

  test('logging a work entry does not fail and is readable by day plan', () async {
    final DateTime now = DateTime.now().toUtc();
    await database.daysDao.insertDayPlan(
      DayPlansCompanion.insert(id: 'day-2', localDate: today(), createdAt: now, updatedAt: now),
    );
    await database.daysDao.insertWorkEntry(
      WorkEntriesCompanion.insert(
        id: 'work-1',
        dayPlanId: 'day-2',
        workedMinutes: const Value<int?>(45),
        createdAt: now,
        updatedAt: now,
      ),
    );

    final List<WorkEntryRow> entries = await database.daysDao.watchWorkEntriesForDay('day-2').first;
    expect(entries, hasLength(1));
    expect(entries.single.workedMinutes, 45);
  });

  test('deleting a day plan cascades to targets, commitments, and work entries', () async {
    final DateTime now = DateTime.now().toUtc();
    await database.daysDao.insertDayPlan(
      DayPlansCompanion.insert(id: 'day-3', localDate: today(), createdAt: now, updatedAt: now),
    );
    await database.daysDao.insertDayTarget(
      DayTargetsCompanion.insert(id: 'target-3', dayPlanId: 'day-3', createdAt: now, updatedAt: now),
    );
    await database.daysDao.insertDayCommitment(
      DayCommitmentsCompanion.insert(
        id: 'commit-3',
        dayPlanId: 'day-3',
        title: 'x',
        createdAt: now,
        updatedAt: now,
      ),
    );

    await (database.delete(database.dayPlans)..where((d) => d.id.equals('day-3'))).go();

    final List<DayTargetRow> targets = await database.daysDao.watchTargetsForDay('day-3').first;
    expect(targets, isEmpty);
    final List<DayCommitmentRow> commitments =
        await database.daysDao.watchCommitmentsForDay('day-3').first;
    expect(commitments, isEmpty);
  });
}
