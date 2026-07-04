/// Data access object for cross-table aggregation queries powering the
/// Metrics and Insights module (plan section 7.11).
///
/// Every query here is read-only aggregation over tables owned by other
/// DAOs (goals, requirements, day planning, craving/procrastination
/// logs, cycle groups) so it lives in its own DAO rather than bloating
/// any single feature's DAO. Queries use raw SQL (`customSelect`) because
/// most of them involve joins, `GROUP BY`, and SQLite date functions that
/// are more readable as SQL than as chained typed-query builders.
///
/// Every "since" filter takes a concrete [DateTime] rather than a nullable
/// one; callers pass [epoch] for "all time" instead of the query needing
/// to branch on null, which keeps every query a single unconditional
/// `WHERE column >= ?` (per plan section 13, "Database performance":
/// prefer simple, predictable queries).
library;

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/day_tables.dart';
import '../tables/goals_table.dart';
import '../tables/requirements_table.dart';
import '../tables/urge_tables.dart';

part 'metrics_dao.g.dart';

/// Sentinel "beginning of time" used as the default `since` bound so every
/// query can use an unconditional `WHERE ... >= ?` instead of branching on
/// null.
final DateTime epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

class WorkStats {
  const WorkStats({
    required this.plannedMinutes,
    required this.actualMinutes,
    required this.daysPlanned,
    required this.daysWorked,
    required this.averageQuality,
  });

  final int plannedMinutes;
  final int actualMinutes;
  final int daysPlanned;
  final int daysWorked;

  /// 1-10, or null if no quality ratings were recorded.
  final double? averageQuality;
}

class CravingOutcomeCounts {
  const CravingOutcomeCounts({
    required this.total,
    required this.survived,
    required this.failed,
    required this.grey,
  });

  final int total;
  final int survived;
  final int failed;
  final int grey;

  double get survivalRatio => total == 0 ? 0 : survived / total;
  double get failureRatio => total == 0 ? 0 : failed / total;
}

class ProcrastinationStats {
  const ProcrastinationStats({required this.eventCount, required this.totalMinutes});

  final int eventCount;
  final int totalMinutes;
}

class CatalogFrequency {
  const CatalogFrequency({required this.catalogId, required this.name, required this.count});

  final String catalogId;
  final String name;
  final int count;
}

class HourBucketCount {
  const HourBucketCount({required this.hour, required this.count});

  /// 0-23, local device time.
  final int hour;
  final int count;
}

class RequirementMinutesRow {
  const RequirementMinutesRow({
    required this.requirementId,
    required this.title,
    required this.minutes,
    required this.eventCount,
  });

  final String requirementId;
  final String title;
  final int minutes;
  final int eventCount;
}

class CravingCycleSummary {
  const CravingCycleSummary({
    required this.cycleId,
    required this.catalogId,
    required this.cycleGroupId,
    required this.goalId,
    required this.requirementId,
    required this.status,
    required this.startedAt,
    required this.eventCount,
    required this.survivedCount,
    required this.failedCount,
    required this.greyCount,
    required this.averageIntensity,
    required this.firstEventAt,
    required this.lastEventAt,
  });

  final String cycleId;
  final String? catalogId;
  final String? cycleGroupId;
  final String? goalId;
  final String? requirementId;
  final String status;
  final DateTime startedAt;
  final int eventCount;
  final int survivedCount;
  final int failedCount;
  final int greyCount;
  final double? averageIntensity;
  final DateTime? firstEventAt;
  final DateTime? lastEventAt;

  /// Wall-clock span from the first to the last event in the cycle. Null
  /// if the cycle has 0-1 events (no gap to measure).
  Duration? get span =>
      (firstEventAt == null || lastEventAt == null) ? null : lastEventAt!.difference(firstEventAt!);
}

class ProcrastinationCycleSummary {
  const ProcrastinationCycleSummary({
    required this.cycleId,
    required this.catalogId,
    required this.cycleGroupId,
    required this.goalId,
    required this.requirementId,
    required this.status,
    required this.startedAt,
    required this.eventCount,
    required this.totalMinutes,
    required this.longestEventMinutes,
  });

  final String cycleId;
  final String? catalogId;
  final String? cycleGroupId;
  final String? goalId;
  final String? requirementId;
  final String status;
  final DateTime startedAt;
  final int eventCount;
  final int totalMinutes;
  final int? longestEventMinutes;
}

@DriftAccessor(tables: <Type>[
  Goals,
  Requirements,
  DayTargets,
  CravingCatalog,
  CravingCycles,
  CravingEvents,
  ProcrastinationCatalog,
  ProcrastinationCycles,
  ProcrastinationEvents,
  CycleGroups,
])
class MetricsDao extends DatabaseAccessor<AppDatabase> with _$MetricsDaoMixin {
  MetricsDao(super.db);

  // ---- Goal / requirement work stats (plan sections 7.4 and 7.5) ----

  Future<WorkStats> getGoalWorkStats(String goalId) {
    return _workStats('goal_id', goalId);
  }

  Future<WorkStats> getRequirementWorkStats(String requirementId) {
    return _workStats('requirement_id', requirementId);
  }

  /// Time allocation across every day target, regardless of which
  /// goal/requirement it belongs to (plan section 7.11, "Dashboard
  /// sections": "Time allocation"). Filters on the owning day plan's
  /// local date so "today"/"this week" filters line up with what the
  /// user actually sees on the day-planning screens.
  Future<WorkStats> getOverallWorkStats({DateTime? since, DateTime? until}) async {
    final String untilClause = until == null ? '' : 'AND dp.local_date < ?';
    final List<Variable<Object>> variables = <Variable<Object>>[
      Variable<DateTime>(since ?? epoch),
      if (until != null) Variable<DateTime>(until),
    ];
    final QueryRow row = (await customSelect(
      'SELECT '
      'COALESCE(SUM(dt.planned_minutes), 0) AS planned, '
      'COALESCE(SUM(dt.actual_minutes), 0) AS actual, '
      'COUNT(DISTINCT dt.day_plan_id) AS days_planned, '
      'COUNT(DISTINCT CASE WHEN dt.actual_minutes IS NOT NULL AND dt.actual_minutes > 0 THEN dt.day_plan_id END) AS days_worked, '
      'AVG(dt.quality_rating) AS avg_quality '
      'FROM day_targets dt JOIN day_plans dp ON dt.day_plan_id = dp.id '
      'WHERE dp.local_date >= ? $untilClause',
      variables: variables,
    ).get())
        .single;

    return WorkStats(
      plannedMinutes: row.read<int>('planned'),
      actualMinutes: row.read<int>('actual'),
      daysPlanned: row.read<int>('days_planned'),
      daysWorked: row.read<int>('days_worked'),
      averageQuality: row.readNullable<double>('avg_quality'),
    );
  }

  Future<WorkStats> _workStats(String column, String id) async {
    final QueryRow row = (await customSelect(
      'SELECT '
      'COALESCE(SUM(planned_minutes), 0) AS planned, '
      'COALESCE(SUM(actual_minutes), 0) AS actual, '
      'COUNT(DISTINCT day_plan_id) AS days_planned, '
      'COUNT(DISTINCT CASE WHEN actual_minutes IS NOT NULL AND actual_minutes > 0 THEN day_plan_id END) AS days_worked, '
      'AVG(quality_rating) AS avg_quality '
      'FROM day_targets WHERE $column = ?',
      variables: <Variable<Object>>[Variable<String>(id)],
    ).get())
        .single;

    return WorkStats(
      plannedMinutes: row.read<int>('planned'),
      actualMinutes: row.read<int>('actual'),
      daysPlanned: row.read<int>('days_planned'),
      daysWorked: row.read<int>('days_worked'),
      averageQuality: row.readNullable<double>('avg_quality'),
    );
  }

  /// Number of `day_targets` rows for [requirementId] that were planned
  /// but never marked done (plan section 7.5, "Resistance score": "Number
  /// of days it was planned but not completed").
  Future<int> countPlannedNotCompletedDayTargets(String requirementId) async {
    final QueryRow row = (await customSelect(
      "SELECT COUNT(*) AS c FROM day_targets WHERE requirement_id = ? AND status != 'done'",
      variables: <Variable<Object>>[Variable<String>(requirementId)],
    ).get())
        .single;
    return row.read<int>('c');
  }

  // ---- Craving outcome counts (plan sections 7.4 and 7.5) ----

  Future<CravingOutcomeCounts> getGoalCravingOutcomeCounts(String goalId) {
    return _cravingOutcomeCounts(column: 'goal_id', id: goalId);
  }

  Future<CravingOutcomeCounts> getRequirementCravingOutcomeCounts(String requirementId) {
    return _cravingOutcomeCounts(column: 'requirement_id', id: requirementId);
  }

  /// Craving outcome totals across every logged event, for the dashboard's
  /// "Today"/"This week" overview and "You survived X% of recorded urges"
  /// style insights (plan section 7.11, "Example insights").
  Future<CravingOutcomeCounts> getOverallCravingOutcomeCounts({DateTime? since, DateTime? until}) {
    return _cravingOutcomeCounts(since: since, until: until);
  }

  Future<CravingOutcomeCounts> _cravingOutcomeCounts({
    String? column,
    String? id,
    DateTime? since,
    DateTime? until,
  }) async {
    final String untilClause = until == null ? '' : 'AND occurred_at < ?';
    final String whereClause =
        column == null ? 'WHERE occurred_at >= ? $untilClause' : 'WHERE $column = ? AND occurred_at >= ? $untilClause';
    final List<Variable<Object>> variables = <Variable<Object>>[
      if (column != null) Variable<String>(id!),
      Variable<DateTime>(since ?? epoch),
      if (until != null) Variable<DateTime>(until),
    ];

    final QueryRow row = (await customSelect(
      'SELECT '
      'COUNT(*) AS total, '
      "SUM(CASE WHEN outcome = 'survived' THEN 1 ELSE 0 END) AS survived, "
      "SUM(CASE WHEN outcome = 'failed' THEN 1 ELSE 0 END) AS failed, "
      "SUM(CASE WHEN outcome = 'grey' THEN 1 ELSE 0 END) AS grey "
      'FROM craving_events $whereClause',
      variables: variables,
    ).get())
        .single;

    return CravingOutcomeCounts(
      total: row.read<int>('total'),
      survived: row.readNullable<int>('survived') ?? 0,
      failed: row.readNullable<int>('failed') ?? 0,
      grey: row.readNullable<int>('grey') ?? 0,
    );
  }

  // ---- Procrastination stats (plan sections 7.4 and 7.5) ----

  Future<ProcrastinationStats> getGoalProcrastinationStats(String goalId) {
    return _procrastinationStats(column: 'goal_id', id: goalId);
  }

  Future<ProcrastinationStats> getRequirementProcrastinationStats(String requirementId) {
    return _procrastinationStats(column: 'requirement_id', id: requirementId);
  }

  /// Procrastination totals across every logged event, for the dashboard's
  /// "Today"/"This week" overview (plan section 7.11, "Dashboard
  /// sections").
  Future<ProcrastinationStats> getOverallProcrastinationStats({DateTime? since, DateTime? until}) {
    return _procrastinationStats(since: since, until: until);
  }

  Future<ProcrastinationStats> _procrastinationStats({
    String? column,
    String? id,
    DateTime? since,
    DateTime? until,
  }) async {
    final String untilClause = until == null ? '' : 'AND started_at < ?';
    final String whereClause = column == null
        ? 'WHERE started_at >= ? $untilClause'
        : 'WHERE $column = ? AND started_at >= ? $untilClause';
    final List<Variable<Object>> variables = <Variable<Object>>[
      if (column != null) Variable<String>(id!),
      Variable<DateTime>(since ?? epoch),
      if (until != null) Variable<DateTime>(until),
    ];

    final QueryRow row = (await customSelect(
      'SELECT COUNT(*) AS events, COALESCE(SUM(duration_minutes), 0) AS minutes '
      'FROM procrastination_events $whereClause',
      variables: variables,
    ).get())
        .single;

    return ProcrastinationStats(
      eventCount: row.read<int>('events'),
      totalMinutes: row.read<int>('minutes'),
    );
  }

  // ---- Craving patterns (plan section 7.8, "Pattern metrics") ----

  Future<List<CatalogFrequency>> mostCommonCravingCatalog({int limit = 5, DateTime? since, DateTime? until}) {
    return _cravingCatalogFrequency(limit: limit, since: since, until: until);
  }

  Future<List<CatalogFrequency>> mostFailedCravingCatalog({int limit = 5, DateTime? since, DateTime? until}) {
    return _cravingCatalogFrequency(limit: limit, since: since, until: until, outcomeFilter: 'failed');
  }

  Future<List<CatalogFrequency>> mostSurvivedCravingCatalog({int limit = 5, DateTime? since, DateTime? until}) {
    return _cravingCatalogFrequency(limit: limit, since: since, until: until, outcomeFilter: 'survived');
  }

  Future<List<CatalogFrequency>> _cravingCatalogFrequency({
    required int limit,
    DateTime? since,
    DateTime? until,
    String? outcomeFilter,
  }) async {
    final String outcomeClause = outcomeFilter == null ? '' : "AND ce.outcome = '$outcomeFilter'";
    final String untilClause = until == null ? '' : 'AND ce.occurred_at < ?';
    final List<QueryRow> rows = await customSelect(
      'SELECT cc.id AS catalog_id, cc.name AS name, COUNT(*) AS count '
      'FROM craving_events ce JOIN craving_catalog cc ON ce.craving_catalog_id = cc.id '
      'WHERE ce.occurred_at >= ? $untilClause $outcomeClause '
      'GROUP BY cc.id ORDER BY count DESC LIMIT ?',
      variables: <Variable<Object>>[
        Variable<DateTime>(since ?? epoch),
        if (until != null) Variable<DateTime>(until),
        Variable<int>(limit),
      ],
    ).get();

    return rows
        .map((QueryRow row) => CatalogFrequency(
              catalogId: row.read<String>('catalog_id'),
              name: row.read<String>('name'),
              count: row.read<int>('count'),
            ))
        .toList(growable: false);
  }

  /// Number of craving events per hour-of-day (0-23, local time), for the
  /// "time-of-day clustering" pattern metric (plan section 7.8).
  ///
  /// Bucketing happens in Dart (rather than via SQLite's `strftime`) so
  /// this does not depend on how Drift happens to serialize `DateTime`
  /// columns internally (unix seconds vs. ISO-8601 text).
  Future<List<HourBucketCount>> cravingTimeOfDayDistribution({DateTime? since, DateTime? until}) async {
    final String untilClause = until == null ? '' : 'AND occurred_at < ?';
    final List<QueryRow> rows = await customSelect(
      'SELECT occurred_at FROM craving_events WHERE occurred_at >= ? $untilClause',
      variables: <Variable<Object>>[
        Variable<DateTime>(since ?? epoch),
        if (until != null) Variable<DateTime>(until),
      ],
    ).get();

    final Map<int, int> counts = <int, int>{};
    for (final QueryRow row in rows) {
      final int hour = row.read<DateTime>('occurred_at').toLocal().hour;
      counts[hour] = (counts[hour] ?? 0) + 1;
    }

    final List<int> hours = counts.keys.toList()..sort();
    return hours
        .map((int hour) => HourBucketCount(hour: hour, count: counts[hour]!))
        .toList(growable: false);
  }

  /// Procrastination catalog items ranked by how often they were logged,
  /// mirroring [mostCommonCravingCatalog] for the dashboard's
  /// "Procrastination patterns" section (plan section 7.11, "Dashboard
  /// sections").
  Future<List<CatalogFrequency>> mostCommonProcrastinationCatalog({
    int limit = 5,
    DateTime? since,
    DateTime? until,
  }) async {
    final String untilClause = until == null ? '' : 'AND pe.started_at < ?';
    final List<QueryRow> rows = await customSelect(
      'SELECT pc.id AS catalog_id, pc.name AS name, COUNT(*) AS count '
      'FROM procrastination_events pe JOIN procrastination_catalog pc '
      'ON pe.procrastination_catalog_id = pc.id '
      'WHERE pe.started_at >= ? $untilClause '
      'GROUP BY pc.id ORDER BY count DESC LIMIT ?',
      variables: <Variable<Object>>[
        Variable<DateTime>(since ?? epoch),
        if (until != null) Variable<DateTime>(until),
        Variable<int>(limit),
      ],
    ).get();

    return rows
        .map((QueryRow row) => CatalogFrequency(
              catalogId: row.read<String>('catalog_id'),
              name: row.read<String>('name'),
              count: row.read<int>('count'),
            ))
        .toList(growable: false);
  }

  // ---- Procrastination patterns (plan section 7.9, "Metrics") ----

  /// Total procrastination minutes per requirement (plan section 7.9,
  /// "Procrastination time by requirement").
  Future<List<RequirementMinutesRow>> procrastinationMinutesByRequirement({
    int limit = 5,
    DateTime? since,
    DateTime? until,
  }) async {
    final String untilClause = until == null ? '' : 'AND pe.started_at < ?';
    final List<QueryRow> rows = await customSelect(
      'SELECT r.id AS requirement_id, r.title AS title, '
      'COALESCE(SUM(pe.duration_minutes), 0) AS minutes, COUNT(*) AS events '
      'FROM procrastination_events pe JOIN requirements r ON pe.requirement_id = r.id '
      'WHERE pe.started_at >= ? $untilClause '
      'GROUP BY r.id ORDER BY minutes DESC LIMIT ?',
      variables: <Variable<Object>>[
        Variable<DateTime>(since ?? epoch),
        if (until != null) Variable<DateTime>(until),
        Variable<int>(limit),
      ],
    ).get();

    return rows
        .map((QueryRow row) => RequirementMinutesRow(
              requirementId: row.read<String>('requirement_id'),
              title: row.read<String>('title'),
              minutes: row.read<int>('minutes'),
              eventCount: row.read<int>('events'),
            ))
        .toList(growable: false);
  }

  // ---- Cycle repetition analysis (plan section 7.11, "Implementation") ----

  Future<List<CravingCycleSummary>> getCravingCycleSummaries({DateTime? since, DateTime? until}) async {
    final String untilClause = until == null ? '' : 'AND cc.started_at < ?';
    final List<QueryRow> rows = await customSelect(
      'SELECT cc.id AS cycle_id, cc.primary_craving_catalog_id AS catalog_id, '
      'cc.cycle_group_id AS cycle_group_id, cc.goal_id AS goal_id, '
      'cc.requirement_id AS requirement_id, cc.status AS status, cc.started_at AS started_at, '
      'COUNT(ce.id) AS event_count, '
      "SUM(CASE WHEN ce.outcome = 'survived' THEN 1 ELSE 0 END) AS survived_count, "
      "SUM(CASE WHEN ce.outcome = 'failed' THEN 1 ELSE 0 END) AS failed_count, "
      "SUM(CASE WHEN ce.outcome = 'grey' THEN 1 ELSE 0 END) AS grey_count, "
      'AVG(ce.intensity_rating) AS avg_intensity, '
      'MIN(ce.occurred_at) AS first_event_at, MAX(ce.occurred_at) AS last_event_at '
      'FROM craving_cycles cc LEFT JOIN craving_events ce ON ce.craving_cycle_id = cc.id '
      'WHERE cc.started_at >= ? $untilClause '
      'GROUP BY cc.id',
      variables: <Variable<Object>>[
        Variable<DateTime>(since ?? epoch),
        if (until != null) Variable<DateTime>(until),
      ],
    ).get();

    return rows
        .map((QueryRow row) => CravingCycleSummary(
              cycleId: row.read<String>('cycle_id'),
              catalogId: row.readNullable<String>('catalog_id'),
              cycleGroupId: row.readNullable<String>('cycle_group_id'),
              goalId: row.readNullable<String>('goal_id'),
              requirementId: row.readNullable<String>('requirement_id'),
              status: row.read<String>('status'),
              startedAt: row.read<DateTime>('started_at'),
              eventCount: row.read<int>('event_count'),
              survivedCount: row.readNullable<int>('survived_count') ?? 0,
              failedCount: row.readNullable<int>('failed_count') ?? 0,
              greyCount: row.readNullable<int>('grey_count') ?? 0,
              averageIntensity: row.readNullable<double>('avg_intensity'),
              firstEventAt: row.readNullable<DateTime>('first_event_at'),
              lastEventAt: row.readNullable<DateTime>('last_event_at'),
            ))
        .toList(growable: false);
  }

  Future<List<ProcrastinationCycleSummary>> getProcrastinationCycleSummaries({
    DateTime? since,
    DateTime? until,
  }) async {
    final String untilClause = until == null ? '' : 'AND pc.started_at < ?';
    final List<QueryRow> rows = await customSelect(
      'SELECT pc.id AS cycle_id, pc.primary_procrastination_catalog_id AS catalog_id, '
      'pc.cycle_group_id AS cycle_group_id, pc.goal_id AS goal_id, '
      'pc.requirement_id AS requirement_id, pc.status AS status, pc.started_at AS started_at, '
      'COUNT(pe.id) AS event_count, '
      'COALESCE(SUM(pe.duration_minutes), 0) AS total_minutes, '
      'MAX(pe.duration_minutes) AS longest_event_minutes '
      'FROM procrastination_cycles pc LEFT JOIN procrastination_events pe '
      'ON pe.procrastination_cycle_id = pc.id '
      'WHERE pc.started_at >= ? $untilClause '
      'GROUP BY pc.id',
      variables: <Variable<Object>>[
        Variable<DateTime>(since ?? epoch),
        if (until != null) Variable<DateTime>(until),
      ],
    ).get();

    return rows
        .map((QueryRow row) => ProcrastinationCycleSummary(
              cycleId: row.read<String>('cycle_id'),
              catalogId: row.readNullable<String>('catalog_id'),
              cycleGroupId: row.readNullable<String>('cycle_group_id'),
              goalId: row.readNullable<String>('goal_id'),
              requirementId: row.readNullable<String>('requirement_id'),
              status: row.read<String>('status'),
              startedAt: row.read<DateTime>('started_at'),
              eventCount: row.read<int>('event_count'),
              totalMinutes: row.read<int>('total_minutes'),
              longestEventMinutes: row.readNullable<int>('longest_event_minutes'),
            ))
        .toList(growable: false);
  }
}
