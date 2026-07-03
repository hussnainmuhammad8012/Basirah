/// Maps between the `goals` Drift row and the `Goal` domain entity.
///
/// Enum parsing is defensive: an unrecognized stored value falls back to a
/// safe default instead of throwing, per the backward-compatibility rules
/// in plan section 8.2 ("Unknown values should be handled safely by
/// mapping to `unknown` rather than crashing").
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/goals_table.dart';
import '../../../../core/utils/delta_text_codec.dart';
import '../../domain/entities/goal.dart';

abstract final class GoalMapper {
  static Goal fromRow(GoalRow row) {
    return Goal(
      id: row.id,
      title: row.title,
      description: DeltaTextCodec.decodeToPlainText(row.descriptionDeltaJson),
      why: DeltaTextCodec.decodeToPlainText(row.whyDeltaJson),
      fulfillmentPlan: DeltaTextCodec.decodeToPlainText(row.fulfillmentPlanDeltaJson),
      createdAt: row.createdAt,
      expectedStartAt: row.expectedStartAt,
      expectedEndAt: row.expectedEndAt,
      minimumHoursValue: row.minimumHoursValue,
      minimumHoursPeriod: _parseMinimumHoursPeriod(row.minimumHoursPeriod),
      activeDaysMask: row.activeDaysMask,
      status: _parseStatus(row.status),
      progressStrategy: _parseProgressStrategy(row.progressStrategy),
      completedAt: row.completedAt,
      finalResult: DeltaTextCodec.decodeToPlainText(row.finalResultDeltaJson),
      lessons: DeltaTextCodec.decodeToPlainText(row.lessonsDeltaJson),
      mistakesToAvoid: DeltaTextCodec.decodeToPlainText(row.mistakesToAvoidDeltaJson),
      futureImprovements: DeltaTextCodec.decodeToPlainText(row.futureImprovementsDeltaJson),
      sortOrder: row.sortOrder,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
    );
  }

  static GoalsCompanion toCompanion(Goal goal) {
    return GoalsCompanion(
      id: Value<String>(goal.id),
      title: Value<String>(goal.title),
      descriptionDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(goal.description)),
      whyDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(goal.why)),
      fulfillmentPlanDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(goal.fulfillmentPlan)),
      createdAt: Value<DateTime>(goal.createdAt),
      expectedStartAt: Value<DateTime?>(goal.expectedStartAt),
      expectedEndAt: Value<DateTime?>(goal.expectedEndAt),
      minimumHoursValue: Value<double?>(goal.minimumHoursValue),
      minimumHoursPeriod: Value<String?>(_periodToString(goal.minimumHoursPeriod)),
      activeDaysMask: Value<int>(goal.activeDaysMask),
      status: Value<String>(_statusToString(goal.status)),
      progressStrategy: Value<String>(_progressStrategyToString(goal.progressStrategy)),
      completedAt: Value<DateTime?>(goal.completedAt),
      finalResultDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(goal.finalResult)),
      lessonsDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(goal.lessons)),
      mistakesToAvoidDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(goal.mistakesToAvoid)),
      futureImprovementsDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(goal.futureImprovements)),
      sortOrder: Value<int>(goal.sortOrder),
      updatedAt: Value<DateTime>(goal.updatedAt),
      deletedAt: Value<DateTime?>(goal.deletedAt),
    );
  }

  static GoalStatus _parseStatus(String value) {
    switch (value) {
      case GoalStatusValues.draft:
        return GoalStatus.draft;
      case GoalStatusValues.active:
        return GoalStatus.active;
      case GoalStatusValues.paused:
        return GoalStatus.paused;
      case GoalStatusValues.completed:
        return GoalStatus.completed;
      case GoalStatusValues.failed:
        return GoalStatus.failed;
      case GoalStatusValues.abandoned:
        return GoalStatus.abandoned;
      default:
        return GoalStatus.draft;
    }
  }

  static String _statusToString(GoalStatus status) {
    switch (status) {
      case GoalStatus.draft:
        return GoalStatusValues.draft;
      case GoalStatus.active:
        return GoalStatusValues.active;
      case GoalStatus.paused:
        return GoalStatusValues.paused;
      case GoalStatus.completed:
        return GoalStatusValues.completed;
      case GoalStatus.failed:
        return GoalStatusValues.failed;
      case GoalStatus.abandoned:
        return GoalStatusValues.abandoned;
    }
  }

  static MinimumHoursPeriod? _parseMinimumHoursPeriod(String? value) {
    switch (value) {
      case MinimumHoursPeriodValues.perDay:
        return MinimumHoursPeriod.perDay;
      case MinimumHoursPeriodValues.perWeek:
        return MinimumHoursPeriod.perWeek;
      case MinimumHoursPeriodValues.total:
        return MinimumHoursPeriod.total;
      default:
        return null;
    }
  }

  static String? _periodToString(MinimumHoursPeriod? period) {
    switch (period) {
      case MinimumHoursPeriod.perDay:
        return MinimumHoursPeriodValues.perDay;
      case MinimumHoursPeriod.perWeek:
        return MinimumHoursPeriodValues.perWeek;
      case MinimumHoursPeriod.total:
        return MinimumHoursPeriodValues.total;
      case null:
        return null;
    }
  }

  static GoalProgressStrategy _parseProgressStrategy(String value) {
    switch (value) {
      case ProgressStrategyValues.manual:
        return GoalProgressStrategy.manual;
      case ProgressStrategyValues.basedOnRequirements:
        return GoalProgressStrategy.basedOnRequirements;
      case ProgressStrategyValues.basedOnWorkedHours:
        return GoalProgressStrategy.basedOnWorkedHours;
      default:
        return GoalProgressStrategy.basedOnRequirements;
    }
  }

  static String _progressStrategyToString(GoalProgressStrategy strategy) {
    switch (strategy) {
      case GoalProgressStrategy.manual:
        return ProgressStrategyValues.manual;
      case GoalProgressStrategy.basedOnRequirements:
        return ProgressStrategyValues.basedOnRequirements;
      case GoalProgressStrategy.basedOnWorkedHours:
        return ProgressStrategyValues.basedOnWorkedHours;
    }
  }
}
