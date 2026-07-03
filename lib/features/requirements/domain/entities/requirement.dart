/// Domain entity for a requirement (plan section 7.5).
///
/// Requirements can be nested via `parentRequirementId`. This entity is a
/// flat node; building the visual tree is a presentation-layer concern.
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'requirement.freezed.dart';

enum RequirementStatus { notStarted, active, blocked, completed, completedLate, skipped }

@freezed
abstract class Requirement with _$Requirement {
  const factory Requirement({
    required String id,
    String? goalId,
    String? parentRequirementId,
    required String title,
    String? description,
    String? whyFits,
    int? importanceRating,
    DateTime? expectedStartAt,
    DateTime? expectedEndAt,
    DateTime? startedAt,
    DateTime? completedAt,
    @Default(RequirementStatus.notStarted) RequirementStatus status,
    String? overallExperience,
    String? lessons,
    @Default(0) int sortOrder,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
  }) = _Requirement;
}
