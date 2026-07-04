/// Domain entity for a craving cycle: a repeated urge episode that may
/// contain several individual craving events (plan section 7.8, "Craving
/// cycle fields").
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/domain/urge_enums.dart';

part 'craving_cycle.freezed.dart';

@freezed
abstract class CravingCycle with _$CravingCycle {
  const factory CravingCycle({
    required String id,
    String? title,
    String? primaryCravingCatalogId,
    String? cycleGroupId,
    String? dayPlanId,
    String? goalId,
    String? requirementId,
    required DateTime startedAt,
    DateTime? endedAt,
    @Default(CycleStatus.active) CycleStatus status,
    String? mainTrigger,
    UrgeOutcome? finalOutcome,
    String? reflection,
    String? whatStoppedIt,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _CravingCycle;
}
