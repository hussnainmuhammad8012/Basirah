/// Domain entity for a day plan (plan section 7.6).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_plan.freezed.dart';

enum DayType { singleGoal, multiGoal, singleRequirement, multiRequirement }

enum DayStatus { planned, active, reviewDue, completed, missed }

@freezed
abstract class DayPlan with _$DayPlan {
  const factory DayPlan({
    required String id,
    required DateTime localDate,
    @Default(DayType.singleGoal) DayType dayType,
    String? title,
    DateTime? plannedStartAt,
    DateTime? plannedEndAt,
    DateTime? endOfDayAt,
    @Default(DayStatus.planned) DayStatus status,
    String? summary,
    String? reflection,
    String? tomorrowRisk,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _DayPlan;
}
