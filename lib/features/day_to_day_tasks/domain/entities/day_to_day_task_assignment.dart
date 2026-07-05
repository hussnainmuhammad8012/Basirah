import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_to_day_task_assignment.freezed.dart';

enum DayToDayTaskStatus { pending, followed, partiallyFollowed, skipped, didNotFollow }

@freezed
abstract class DayToDayTaskAssignment with _$DayToDayTaskAssignment {
  const factory DayToDayTaskAssignment({
    required String id,
    required String dayPlanId,
    String? taskId,
    required String title,
    @Default(DayToDayTaskStatus.pending) DayToDayTaskStatus status,
    String? justification,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _DayToDayTaskAssignment;
}
