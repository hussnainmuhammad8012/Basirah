/// Maps between the `procrastination_catalog` Drift row and the
/// [ProcrastinationCatalogItem] domain entity.
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/delta_text_codec.dart';
import '../../domain/entities/procrastination_catalog_item.dart';

abstract final class ProcrastinationCatalogItemMapper {
  static ProcrastinationCatalogItem fromRow(ProcrastinationCatalogRow row) {
    return ProcrastinationCatalogItem(
      id: row.id,
      name: row.name,
      description: DeltaTextCodec.decodeToPlainText(row.descriptionDeltaJson),
      commonCause: DeltaTextCodec.decodeToPlainText(row.commonCauseDeltaJson),
      suggestedFix: DeltaTextCodec.decodeToPlainText(row.suggestedFixDeltaJson),
      isActive: row.isActive,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
    );
  }

  static ProcrastinationCatalogCompanion toCompanion(ProcrastinationCatalogItem item) {
    return ProcrastinationCatalogCompanion(
      id: Value<String>(item.id),
      name: Value<String>(item.name),
      descriptionDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(item.description)),
      commonCauseDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(item.commonCause)),
      suggestedFixDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(item.suggestedFix)),
      isActive: Value<bool>(item.isActive),
      createdAt: Value<DateTime>(item.createdAt),
      updatedAt: Value<DateTime>(item.updatedAt),
      deletedAt: Value<DateTime?>(item.deletedAt),
    );
  }
}
