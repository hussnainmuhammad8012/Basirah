/// Domain entity for a day target: one selected goal or requirement to
/// work on during a given day plan (plan section 7.6, "Work entries").
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_target.freezed.dart';

enum DayTargetStatus { pending, inProgress, done, skipped }

@freezed
abstract class DayTarget with _$DayTarget {
  const factory DayTarget({
    required String id,
    required String dayPlanId,
    String? goalId,
    String? requirementId,
    int? plannedMinutes,
    int? actualMinutes,
    int? qualityRating,
    String? note,
    String? covered,
    String? left,
    @Default(DayTargetStatus.pending) DayTargetStatus status,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _DayTarget;
}
