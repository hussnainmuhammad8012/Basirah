/// Domain entity for a single logged work entry within a day (plan
/// section 7.6, "Work entries").
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'work_entry.freezed.dart';

@freezed
abstract class WorkEntry with _$WorkEntry {
  const factory WorkEntry({
    required String id,
    required String dayPlanId,
    String? goalId,
    String? requirementId,
    DateTime? startedAt,
    DateTime? endedAt,
    int? workedMinutes,
    int? qualityRating,
    String? whatWorkedOn,
    String? covered,
    String? left,
    String? note,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _WorkEntry;
}
