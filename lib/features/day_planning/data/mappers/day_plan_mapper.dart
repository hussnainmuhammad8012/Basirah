/// Maps between the `day_plans` Drift row and the `DayPlan` domain entity.
/// See `GoalMapper` for the enum-safety/rich-text conventions followed
/// here.
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/day_tables.dart';
import '../../../../core/utils/delta_text_codec.dart';
import '../../domain/entities/day_plan.dart';

abstract final class DayPlanMapper {
  static DayPlan fromRow(DayPlanRow row) {
    return DayPlan(
      id: row.id,
      localDate: row.localDate,
      dayType: _parseDayType(row.dayType),
      title: row.title,
      plannedStartAt: row.plannedStartAt,
      plannedEndAt: row.plannedEndAt,
      endOfDayAt: row.endOfDayAt,
      status: _parseStatus(row.status),
      summary: DeltaTextCodec.decodeToPlainText(row.summaryDeltaJson),
      reflection: DeltaTextCodec.decodeToPlainText(row.reflectionDeltaJson),
      tomorrowRisk: DeltaTextCodec.decodeToPlainText(row.tomorrowRiskDeltaJson),
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static DayPlansCompanion toCompanion(DayPlan dayPlan) {
    return DayPlansCompanion(
      id: Value<String>(dayPlan.id),
      localDate: Value<DateTime>(dayPlan.localDate),
      dayType: Value<String>(_dayTypeToString(dayPlan.dayType)),
      title: Value<String?>(dayPlan.title),
      plannedStartAt: Value<DateTime?>(dayPlan.plannedStartAt),
      plannedEndAt: Value<DateTime?>(dayPlan.plannedEndAt),
      endOfDayAt: Value<DateTime?>(dayPlan.endOfDayAt),
      status: Value<String>(_statusToString(dayPlan.status)),
      summaryDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(dayPlan.summary)),
      reflectionDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(dayPlan.reflection)),
      tomorrowRiskDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(dayPlan.tomorrowRisk)),
      createdAt: Value<DateTime>(dayPlan.createdAt),
      updatedAt: Value<DateTime>(dayPlan.updatedAt),
    );
  }

  static DayType _parseDayType(String value) {
    switch (value) {
      case DayTypeValues.singleGoal:
        return DayType.singleGoal;
      case DayTypeValues.multiGoal:
        return DayType.multiGoal;
      case DayTypeValues.singleRequirement:
        return DayType.singleRequirement;
      case DayTypeValues.multiRequirement:
        return DayType.multiRequirement;
      default:
        return DayType.singleGoal;
    }
  }

  static String _dayTypeToString(DayType type) {
    switch (type) {
      case DayType.singleGoal:
        return DayTypeValues.singleGoal;
      case DayType.multiGoal:
        return DayTypeValues.multiGoal;
      case DayType.singleRequirement:
        return DayTypeValues.singleRequirement;
      case DayType.multiRequirement:
        return DayTypeValues.multiRequirement;
    }
  }

  static DayStatus _parseStatus(String value) {
    switch (value) {
      case DayStatusValues.planned:
        return DayStatus.planned;
      case DayStatusValues.active:
        return DayStatus.active;
      case DayStatusValues.reviewDue:
        return DayStatus.reviewDue;
      case DayStatusValues.completed:
        return DayStatus.completed;
      case DayStatusValues.missed:
        return DayStatus.missed;
      default:
        return DayStatus.planned;
    }
  }

  static String _statusToString(DayStatus status) {
    switch (status) {
      case DayStatus.planned:
        return DayStatusValues.planned;
      case DayStatus.active:
        return DayStatusValues.active;
      case DayStatus.reviewDue:
        return DayStatusValues.reviewDue;
      case DayStatus.completed:
        return DayStatusValues.completed;
      case DayStatus.missed:
        return DayStatusValues.missed;
    }
  }
}
