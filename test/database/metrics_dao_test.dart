/// Database tests for [MetricsDao] aggregation queries (plan section 18,
/// "Database tests" and Phase 6 validation: "DAO tests for aggregation
/// queries" / "DAO tests for cycle repetition queries").
library;

import 'package:basirah/core/database/app_database.dart';
import 'package:basirah/core/database/daos/metrics_dao.dart';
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

  DateTime t(int minutesFromNow) => DateTime.now().toUtc().add(Duration(minutes: minutesFromNow));

  Future<void> insertGoal(String id) async {
    final DateTime now = t(0);
    await database.into(database.goals).insert(
          GoalsCompanion.insert(id: id, title: 'Goal $id', createdAt: now, updatedAt: now),
        );
  }

  Future<void> insertRequirement(String id, String goalId, {String title = 'Requirement'}) async {
    final DateTime now = t(0);
    await database.into(database.requirements).insert(
          RequirementsCompanion.insert(
            id: id,
            goalId: Value<String?>(goalId),
            title: title,
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  Future<void> insertDayPlan(String id) async {
    final DateTime now = t(0);
    await database.daysDao.insertDayPlan(
      DayPlansCompanion.insert(id: id, localDate: now, createdAt: now, updatedAt: now),
    );
  }

  Future<void> insertDayTarget(
    String id, {
    required String dayPlanId,
    String? goalId,
    String? requirementId,
    int? plannedMinutes,
    int? actualMinutes,
    int? qualityRating,
    String status = 'pending',
  }) async {
    final DateTime now = t(0);
    await database.daysDao.insertDayTarget(
      DayTargetsCompanion.insert(
        id: id,
        dayPlanId: dayPlanId,
        goalId: Value<String?>(goalId),
        requirementId: Value<String?>(requirementId),
        plannedMinutes: Value<int?>(plannedMinutes),
        actualMinutes: Value<int?>(actualMinutes),
        qualityRating: Value<int?>(qualityRating),
        status: Value<String>(status),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> insertCravingCatalog(String id, String name) async {
    final DateTime now = t(0);
    await database.urgeLogsDao.insertCravingCatalog(
      CravingCatalogCompanion.insert(id: id, name: name, createdAt: now, updatedAt: now),
    );
  }

  Future<void> insertCravingEvent(
    String id, {
    String? catalogId,
    String? goalId,
    String? requirementId,
    String? cycleId,
    required DateTime occurredAt,
    String outcome = 'unknown',
    int? intensityRating,
  }) async {
    final DateTime now = t(0);
    await database.urgeLogsDao.insertCravingEvent(
      CravingEventsCompanion.insert(
        id: id,
        cravingCatalogId: Value<String?>(catalogId),
        cravingCycleId: Value<String?>(cycleId),
        goalId: Value<String?>(goalId),
        requirementId: Value<String?>(requirementId),
        occurredAt: occurredAt,
        outcome: Value<String>(outcome),
        intensityRating: Value<int?>(intensityRating),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> insertCravingCycle(
    String id, {
    String? catalogId,
    String? goalId,
    String? requirementId,
    String? cycleGroupId,
    required DateTime startedAt,
  }) async {
    final DateTime now = t(0);
    await database.urgeLogsDao.insertCravingCycle(
      CravingCyclesCompanion.insert(
        id: id,
        primaryCravingCatalogId: Value<String?>(catalogId),
        goalId: Value<String?>(goalId),
        requirementId: Value<String?>(requirementId),
        cycleGroupId: Value<String?>(cycleGroupId),
        startedAt: startedAt,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> insertProcrastinationEvent(
    String id, {
    String? goalId,
    String? requirementId,
    String? cycleId,
    required DateTime startedAt,
    int? durationMinutes,
  }) async {
    final DateTime now = t(0);
    await database.urgeLogsDao.insertProcrastinationEvent(
      ProcrastinationEventsCompanion.insert(
        id: id,
        procrastinationCycleId: Value<String?>(cycleId),
        goalId: Value<String?>(goalId),
        requirementId: Value<String?>(requirementId),
        startedAt: startedAt,
        durationMinutes: Value<int?>(durationMinutes),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> insertProcrastinationCycle(
    String id, {
    String? goalId,
    String? requirementId,
    required DateTime startedAt,
  }) async {
    final DateTime now = t(0);
    await database.urgeLogsDao.insertProcrastinationCycle(
      ProcrastinationCyclesCompanion.insert(
        id: id,
        goalId: Value<String?>(goalId),
        requirementId: Value<String?>(requirementId),
        startedAt: startedAt,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  group('work stats', () {
    test('getGoalWorkStats sums planned/actual minutes and counts days worked', () async {
      await insertGoal('goal-1');
      await insertDayPlan('day-1');
      await insertDayPlan('day-2');
      await insertDayTarget('t1',
          dayPlanId: 'day-1', goalId: 'goal-1', plannedMinutes: 60, actualMinutes: 30, qualityRating: 8);
      await insertDayTarget('t2', dayPlanId: 'day-2', goalId: 'goal-1', plannedMinutes: 30, actualMinutes: 0);

      final WorkStats stats = await database.metricsDao.getGoalWorkStats('goal-1');
      expect(stats.plannedMinutes, 90);
      expect(stats.actualMinutes, 30);
      expect(stats.daysPlanned, 2);
      expect(stats.daysWorked, 1);
      expect(stats.averageQuality, 8);
    });

    test('getRequirementWorkStats scopes to the requirement, not the whole goal', () async {
      await insertGoal('goal-1');
      await insertRequirement('req-1', 'goal-1');
      await insertRequirement('req-2', 'goal-1');
      await insertDayPlan('day-1');
      await insertDayTarget('t1', dayPlanId: 'day-1', requirementId: 'req-1', actualMinutes: 45);
      await insertDayTarget('t2', dayPlanId: 'day-1', requirementId: 'req-2', actualMinutes: 15);

      final WorkStats stats = await database.metricsDao.getRequirementWorkStats('req-1');
      expect(stats.actualMinutes, 45);
    });

    test('countPlannedNotCompletedDayTargets excludes done targets', () async {
      await insertGoal('goal-1');
      await insertRequirement('req-1', 'goal-1');
      await insertDayPlan('day-1');
      await insertDayPlan('day-2');
      await insertDayTarget('t1', dayPlanId: 'day-1', requirementId: 'req-1', status: 'done');
      await insertDayTarget('t2', dayPlanId: 'day-2', requirementId: 'req-1', status: 'skipped');

      final int count = await database.metricsDao.countPlannedNotCompletedDayTargets('req-1');
      expect(count, 1);
    });
  });

  group('craving outcome counts', () {
    test('getGoalCravingOutcomeCounts tallies outcomes for a goal', () async {
      await insertGoal('goal-1');
      await insertCravingEvent('e1', goalId: 'goal-1', occurredAt: t(0), outcome: 'survived');
      await insertCravingEvent('e2', goalId: 'goal-1', occurredAt: t(1), outcome: 'failed');
      await insertCravingEvent('e3', goalId: 'goal-1', occurredAt: t(2), outcome: 'grey');
      await insertCravingEvent('e4', goalId: 'goal-1', occurredAt: t(3), outcome: 'survived');

      final CravingOutcomeCounts counts = await database.metricsDao.getGoalCravingOutcomeCounts('goal-1');
      expect(counts.total, 4);
      expect(counts.survived, 2);
      expect(counts.failed, 1);
      expect(counts.grey, 1);
      expect(counts.survivalRatio, 0.5);
    });

    test('getRequirementCravingOutcomeCounts scopes to the requirement', () async {
      await insertGoal('goal-1');
      await insertRequirement('req-1', 'goal-1');
      await insertCravingEvent('e1', requirementId: 'req-1', occurredAt: t(0), outcome: 'failed');
      await insertCravingEvent('e2', goalId: 'goal-1', occurredAt: t(1), outcome: 'failed');

      final CravingOutcomeCounts counts =
          await database.metricsDao.getRequirementCravingOutcomeCounts('req-1');
      expect(counts.total, 1);
      expect(counts.failed, 1);
    });
  });

  group('procrastination stats', () {
    test('getGoalProcrastinationStats sums minutes and counts events', () async {
      await insertGoal('goal-1');
      await insertProcrastinationEvent('e1', goalId: 'goal-1', startedAt: t(0), durationMinutes: 20);
      await insertProcrastinationEvent('e2', goalId: 'goal-1', startedAt: t(1), durationMinutes: 40);

      final ProcrastinationStats stats = await database.metricsDao.getGoalProcrastinationStats('goal-1');
      expect(stats.eventCount, 2);
      expect(stats.totalMinutes, 60);
    });
  });

  group('craving catalog frequency', () {
    test('mostCommonCravingCatalog ranks by event count descending', () async {
      await insertCravingCatalog('c1', 'Sugar');
      await insertCravingCatalog('c2', 'Social media');
      await insertCravingEvent('e1', catalogId: 'c1', occurredAt: t(0));
      await insertCravingEvent('e2', catalogId: 'c1', occurredAt: t(1));
      await insertCravingEvent('e3', catalogId: 'c2', occurredAt: t(2));

      final List<CatalogFrequency> result = await database.metricsDao.mostCommonCravingCatalog();
      expect(result, hasLength(2));
      expect(result.first.catalogId, 'c1');
      expect(result.first.count, 2);
    });

    test('mostFailedCravingCatalog only counts failed outcomes', () async {
      await insertCravingCatalog('c1', 'Sugar');
      await insertCravingEvent('e1', catalogId: 'c1', occurredAt: t(0), outcome: 'failed');
      await insertCravingEvent('e2', catalogId: 'c1', occurredAt: t(1), outcome: 'survived');

      final List<CatalogFrequency> result = await database.metricsDao.mostFailedCravingCatalog();
      expect(result, hasLength(1));
      expect(result.single.count, 1);
    });

    test('since filter excludes events before the given time', () async {
      await insertCravingCatalog('c1', 'Sugar');
      await insertCravingEvent('e1', catalogId: 'c1', occurredAt: t(-100));
      await insertCravingEvent('e2', catalogId: 'c1', occurredAt: t(0));

      final List<CatalogFrequency> result =
          await database.metricsDao.mostCommonCravingCatalog(since: t(-10));
      expect(result.single.count, 1);
    });

    test('until filter excludes events at or after the given time', () async {
      await insertCravingCatalog('c1', 'Sugar');
      await insertCravingEvent('e1', catalogId: 'c1', occurredAt: t(0));
      await insertCravingEvent('e2', catalogId: 'c1', occurredAt: t(100));

      final List<CatalogFrequency> result =
          await database.metricsDao.mostCommonCravingCatalog(until: t(50));
      expect(result.single.count, 1);
    });
  });

  group('time-of-day distribution', () {
    test('buckets craving events by local hour', () async {
      final DateTime morning = DateTime(2030, 1, 1, 8, 0).toUtc();
      final DateTime evening = DateTime(2030, 1, 1, 20, 0).toUtc();
      await insertCravingEvent('e1', occurredAt: morning);
      await insertCravingEvent('e2', occurredAt: evening);
      await insertCravingEvent('e3', occurredAt: evening);

      final List<HourBucketCount> buckets = await database.metricsDao.cravingTimeOfDayDistribution();
      expect(buckets, hasLength(2));
      expect(buckets.map((HourBucketCount b) => b.count), containsAll(<int>[1, 2]));
    });
  });

  group('procrastination minutes by requirement', () {
    test('ranks requirements by total procrastination minutes', () async {
      await insertGoal('goal-1');
      await insertRequirement('req-1', 'goal-1', title: 'Hard requirement');
      await insertRequirement('req-2', 'goal-1', title: 'Easy requirement');
      await insertProcrastinationEvent('e1', requirementId: 'req-1', startedAt: t(0), durationMinutes: 90);
      await insertProcrastinationEvent('e2', requirementId: 'req-2', startedAt: t(1), durationMinutes: 10);

      final List<RequirementMinutesRow> result =
          await database.metricsDao.procrastinationMinutesByRequirement();
      expect(result, hasLength(2));
      expect(result.first.requirementId, 'req-1');
      expect(result.first.minutes, 90);
      expect(result.first.title, 'Hard requirement');
    });
  });

  group('overall craving/procrastination stats', () {
    test('getOverallCravingOutcomeCounts tallies across every goal/requirement', () async {
      await insertGoal('goal-1');
      await insertCravingEvent('e1', goalId: 'goal-1', occurredAt: t(0), outcome: 'survived');
      await insertCravingEvent('e2', occurredAt: t(1), outcome: 'failed');

      final CravingOutcomeCounts counts = await database.metricsDao.getOverallCravingOutcomeCounts();
      expect(counts.total, 2);
      expect(counts.survived, 1);
      expect(counts.failed, 1);
    });

    test('getOverallCravingOutcomeCounts respects the since filter', () async {
      await insertCravingEvent('e1', occurredAt: t(-100), outcome: 'survived');
      await insertCravingEvent('e2', occurredAt: t(0), outcome: 'failed');

      final CravingOutcomeCounts counts =
          await database.metricsDao.getOverallCravingOutcomeCounts(since: t(-10));
      expect(counts.total, 1);
      expect(counts.failed, 1);
    });

    test('getOverallProcrastinationStats sums minutes across every event', () async {
      await insertProcrastinationEvent('e1', startedAt: t(0), durationMinutes: 20);
      await insertProcrastinationEvent('e2', startedAt: t(1), durationMinutes: 10);

      final ProcrastinationStats stats = await database.metricsDao.getOverallProcrastinationStats();
      expect(stats.eventCount, 2);
      expect(stats.totalMinutes, 30);
    });

    test('getOverallWorkStats sums minutes across every day target since a given date', () async {
      await insertDayPlan('day-1');
      await insertDayTarget('t1', dayPlanId: 'day-1', plannedMinutes: 60, actualMinutes: 45);

      final WorkStats stats = await database.metricsDao.getOverallWorkStats();
      expect(stats.plannedMinutes, 60);
      expect(stats.actualMinutes, 45);
    });
  });

  group('procrastination catalog frequency', () {
    test('mostCommonProcrastinationCatalog ranks by event count descending', () async {
      final DateTime now = t(0);
      await database.urgeLogsDao.insertProcrastinationCatalog(
        ProcrastinationCatalogCompanion.insert(id: 'pc1', name: 'Social media', createdAt: now, updatedAt: now),
      );
      await database.urgeLogsDao.insertProcrastinationCatalog(
        ProcrastinationCatalogCompanion.insert(id: 'pc2', name: 'Cleaning', createdAt: now, updatedAt: now),
      );
      await insertProcrastinationEvent('e1', startedAt: t(0));
      await insertProcrastinationEvent('e2', startedAt: t(1));

      // Link events to catalog items directly since the helper above does not.
      await (database.update(database.procrastinationEvents)
            ..where((tbl) => tbl.id.equals('e1')))
          .write(const ProcrastinationEventsCompanion(procrastinationCatalogId: Value<String?>('pc1')));
      await (database.update(database.procrastinationEvents)
            ..where((tbl) => tbl.id.equals('e2')))
          .write(const ProcrastinationEventsCompanion(procrastinationCatalogId: Value<String?>('pc1')));

      final List<CatalogFrequency> result = await database.metricsDao.mostCommonProcrastinationCatalog();
      expect(result, hasLength(1));
      expect(result.first.catalogId, 'pc1');
      expect(result.first.count, 2);
    });
  });

  group('cycle summaries', () {
    test('getCravingCycleSummaries aggregates events per cycle', () async {
      await insertCravingCatalog('c1', 'Sugar');
      final DateTime start = t(0);
      await insertCravingCycle('cycle-1', catalogId: 'c1', startedAt: start);
      await insertCravingEvent('e1',
          catalogId: 'c1', cycleId: 'cycle-1', occurredAt: start, outcome: 'failed', intensityRating: 8);
      await insertCravingEvent('e2',
          catalogId: 'c1',
          cycleId: 'cycle-1',
          occurredAt: start.add(const Duration(minutes: 30)),
          outcome: 'survived',
          intensityRating: 4);

      final List<CravingCycleSummary> summaries = await database.metricsDao.getCravingCycleSummaries();
      expect(summaries, hasLength(1));
      final CravingCycleSummary summary = summaries.single;
      expect(summary.eventCount, 2);
      expect(summary.failedCount, 1);
      expect(summary.survivedCount, 1);
      expect(summary.averageIntensity, 6);
      expect(summary.span, const Duration(minutes: 30));
    });

    test('until filter excludes cycles started at or after the given time', () async {
      await insertCravingCycle('cycle-1', startedAt: t(0));
      await insertCravingCycle('cycle-2', startedAt: t(100));

      final List<CravingCycleSummary> summaries =
          await database.metricsDao.getCravingCycleSummaries(until: t(50));
      expect(summaries.map((CravingCycleSummary s) => s.cycleId), <String>['cycle-1']);
    });

    test('a cycle with no events still appears with a zero event count', () async {
      await insertCravingCycle('cycle-1', startedAt: t(0));

      final List<CravingCycleSummary> summaries = await database.metricsDao.getCravingCycleSummaries();
      expect(summaries.single.eventCount, 0);
      expect(summaries.single.span, isNull);
    });

    test('getProcrastinationCycleSummaries aggregates minutes and longest event', () async {
      final DateTime start = t(0);
      await insertProcrastinationCycle('cycle-1', goalId: null, startedAt: start);
      await insertProcrastinationEvent('e1', cycleId: 'cycle-1', startedAt: start, durationMinutes: 15);
      await insertProcrastinationEvent('e2',
          cycleId: 'cycle-1', startedAt: start.add(const Duration(minutes: 5)), durationMinutes: 45);

      final List<ProcrastinationCycleSummary> summaries =
          await database.metricsDao.getProcrastinationCycleSummaries();
      expect(summaries, hasLength(1));
      final ProcrastinationCycleSummary summary = summaries.single;
      expect(summary.eventCount, 2);
      expect(summary.totalMinutes, 60);
      expect(summary.longestEventMinutes, 45);
    });
  });
}
