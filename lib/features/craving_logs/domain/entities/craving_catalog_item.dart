/// Domain entity for a craving catalog item: the repeated craving identity
/// (plan section 7.8, "Craving catalog fields").
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'craving_catalog_item.freezed.dart';

@freezed
abstract class CravingCatalogItem with _$CravingCatalogItem {
  const factory CravingCatalogItem({
    required String id,
    required String name,
    String? explanation,
    String? category,
    String? defaultCopingNote,
    @Default(true) bool isActive,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
  }) = _CravingCatalogItem;
}
