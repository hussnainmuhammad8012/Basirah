/// Domain entity for a cycle group: an optional higher-level grouping of
/// related craving/procrastination cycles (plan section 7.10, "Group
/// fields").
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/domain/urge_enums.dart';

part 'cycle_group.freezed.dart';

@freezed
abstract class CycleGroup with _$CycleGroup {
  const factory CycleGroup({
    required String id,
    required String name,
    String? description,
    @Default(CycleGroupType.mixed) CycleGroupType groupType,
    int? colorValue,
    String? iconName,
    @Default(true) bool isActive,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
  }) = _CycleGroup;
}
