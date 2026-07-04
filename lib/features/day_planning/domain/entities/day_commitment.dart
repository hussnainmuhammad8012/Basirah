/// Domain entity for one of a day's (typically three) must-do commitments
/// (plan section 7.6).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_commitment.freezed.dart';

enum CommitmentStatus { pending, done, partial, missed }

@freezed
abstract class DayCommitment with _$DayCommitment {
  const factory DayCommitment({
    required String id,
    required String dayPlanId,
    required String title,
    String? details,
    String? linkedGoalId,
    String? linkedRequirementId,
    @Default(CommitmentStatus.pending) CommitmentStatus status,
    String? resultNote,
    @Default(0) int sortOrder,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _DayCommitment;
}
