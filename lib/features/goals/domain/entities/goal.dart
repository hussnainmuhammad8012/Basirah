/// Domain entity for a goal (plan section 7.4).
///
/// This is the pure, Flutter-independent representation of a goal used by
/// use cases and presentation controllers. Rich text fields are exposed as
/// plain strings here; the data layer converts to/from Quill Delta JSON
/// for storage (see `DeltaTextCodec`).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'goal.freezed.dart';

/// Stable string values are defined in `GoalStatusValues`
/// (core/database/tables/goals_table.dart). This enum is the domain-layer
/// mirror used by app code; mapping happens in `goal_mapper.dart`.
enum GoalStatus { draft, active, paused, completed, failed, abandoned }

enum MinimumHoursPeriod { perDay, perWeek, total }

enum GoalProgressStrategy { manual, basedOnRequirements, basedOnWorkedHours }

@freezed
abstract class Goal with _$Goal {
  const factory Goal({
    required String id,
    required String title,
    String? description,
    String? why,
    String? fulfillmentPlan,
    required DateTime createdAt,
    DateTime? expectedStartAt,
    DateTime? expectedEndAt,
    double? minimumHoursValue,
    MinimumHoursPeriod? minimumHoursPeriod,
    @Default(127) int activeDaysMask,
    @Default(GoalStatus.draft) GoalStatus status,
    @Default(GoalProgressStrategy.basedOnRequirements) GoalProgressStrategy progressStrategy,
    DateTime? completedAt,
    String? finalResult,
    String? lessons,
    String? mistakesToAvoid,
    String? futureImprovements,
    @Default(0) int sortOrder,
    required DateTime updatedAt,
    DateTime? deletedAt,
  }) = _Goal;
}
