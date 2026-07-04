/// Maps between the `craving_catalog` Drift row and the
/// [CravingCatalogItem] domain entity.
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/delta_text_codec.dart';
import '../../domain/entities/craving_catalog_item.dart';

abstract final class CravingCatalogItemMapper {
  static CravingCatalogItem fromRow(CravingCatalogRow row) {
    return CravingCatalogItem(
      id: row.id,
      name: row.name,
      explanation: DeltaTextCodec.decodeToPlainText(row.explanationDeltaJson),
      category: row.category,
      defaultCopingNote: DeltaTextCodec.decodeToPlainText(row.defaultCopingNoteDeltaJson),
      isActive: row.isActive,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
    );
  }

  static CravingCatalogCompanion toCompanion(CravingCatalogItem item) {
    return CravingCatalogCompanion(
      id: Value<String>(item.id),
      name: Value<String>(item.name),
      explanationDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(item.explanation)),
      category: Value<String?>(item.category),
      defaultCopingNoteDeltaJson:
          Value<String?>(DeltaTextCodec.encodePlainText(item.defaultCopingNote)),
      isActive: Value<bool>(item.isActive),
      createdAt: Value<DateTime>(item.createdAt),
      updatedAt: Value<DateTime>(item.updatedAt),
      deletedAt: Value<DateTime?>(item.deletedAt),
    );
  }
}
