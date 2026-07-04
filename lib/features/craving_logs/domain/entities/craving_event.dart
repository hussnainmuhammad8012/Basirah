/// Domain entity for one specific craving occurrence, inside or outside a
/// cycle (plan section 7.8, "Craving event fields").
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/domain/urge_enums.dart';

part 'craving_event.freezed.dart';

@freezed
abstract class CravingEvent with _$CravingEvent {
  const factory CravingEvent({
    required String id,
    String? cravingCatalogId,
    String? cravingCycleId,
    String? dayPlanId,
    String? goalId,
    String? requirementId,
    String? freeTextName,
    required DateTime occurredAt,
    int? sequenceInCycle,
    @Default(CauseType.unknown) CauseType causeType,
    String? locationText,
    String? environment,
    int? peopleAroundCount,
    @Default(TemperatureType.unknown) TemperatureType temperatureType,
    String? trigger,
    int? intensityRating,
    @Default(UrgeOutcome.unknown) UrgeOutcome outcome,
    String? whatHappened,
    String? experience,
    String? whatHelped,
    String? whatMadeWorse,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _CravingEvent;
}
