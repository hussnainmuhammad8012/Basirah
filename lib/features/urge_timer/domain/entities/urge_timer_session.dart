/// Domain entity for one run of the 90-second urge timer (plan section
/// 7.7, "Timer data captured").
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/domain/urge_enums.dart';

part 'urge_timer_session.freezed.dart';

@freezed
abstract class UrgeTimerSession with _$UrgeTimerSession {
  const factory UrgeTimerSession({
    required String id,
    required DateTime startedAt,
    DateTime? endedAt,
    int? completedDurationSeconds,
    @Default(false) bool wasCompleted,
    @Default(false) bool wasInterrupted,
    int? initialIntensity,
    int? midIntensity,
    int? finalIntensity,
    @Default(UrgeOutcome.unknown) UrgeOutcome outcome,
    @Default(TimerSelectedType.unspecified) TimerSelectedType selectedType,
    String? cravingCycleId,
    String? cravingEventId,
    String? procrastinationCycleId,
    String? procrastinationEventId,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _UrgeTimerSession;
}
