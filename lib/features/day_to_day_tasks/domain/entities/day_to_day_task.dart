import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_to_day_task.freezed.dart';

@freezed
abstract class DayToDayTask with _$DayToDayTask {
  const factory DayToDayTask({
    required String id,
    required String title,
    String? description,
    String? why,
    @Default(true) bool isActive,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
  }) = _DayToDayTask;
}
