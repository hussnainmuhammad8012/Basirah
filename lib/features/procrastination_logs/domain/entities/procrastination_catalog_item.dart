/// Domain entity for a procrastination catalog item: the repeated
/// avoidance-pattern identity (plan section 7.9, "Procrastination catalog
/// fields").
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'procrastination_catalog_item.freezed.dart';

@freezed
abstract class ProcrastinationCatalogItem with _$ProcrastinationCatalogItem {
  const factory ProcrastinationCatalogItem({
    required String id,
    required String name,
    String? description,
    String? commonCause,
    String? suggestedFix,
    @Default(true) bool isActive,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
  }) = _ProcrastinationCatalogItem;
}
