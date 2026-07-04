/// Maps between the `cycle_groups` Drift row and the [CycleGroup] domain
/// entity.
library;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/urge_tables.dart';
import '../../../../core/domain/urge_enums.dart';
import '../../../../core/utils/delta_text_codec.dart';
import '../../domain/entities/cycle_group.dart';

abstract final class CycleGroupMapper {
  static CycleGroup fromRow(CycleGroupRow row) {
    return CycleGroup(
      id: row.id,
      name: row.name,
      description: DeltaTextCodec.decodeToPlainText(row.descriptionDeltaJson),
      groupType: _parseGroupType(row.groupType),
      colorValue: row.colorValue,
      iconName: row.iconName,
      isActive: row.isActive,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
    );
  }

  static CycleGroupsCompanion toCompanion(CycleGroup group) {
    return CycleGroupsCompanion(
      id: Value<String>(group.id),
      name: Value<String>(group.name),
      descriptionDeltaJson: Value<String?>(DeltaTextCodec.encodePlainText(group.description)),
      groupType: Value<String>(_groupTypeToString(group.groupType)),
      colorValue: Value<int?>(group.colorValue),
      iconName: Value<String?>(group.iconName),
      isActive: Value<bool>(group.isActive),
      createdAt: Value<DateTime>(group.createdAt),
      updatedAt: Value<DateTime>(group.updatedAt),
      deletedAt: Value<DateTime?>(group.deletedAt),
    );
  }

  static CycleGroupType _parseGroupType(String value) {
    switch (value) {
      case CycleGroupTypeValues.craving:
        return CycleGroupType.craving;
      case CycleGroupTypeValues.procrastination:
        return CycleGroupType.procrastination;
      default:
        return CycleGroupType.mixed;
    }
  }

  static String _groupTypeToString(CycleGroupType type) {
    switch (type) {
      case CycleGroupType.craving:
        return CycleGroupTypeValues.craving;
      case CycleGroupType.procrastination:
        return CycleGroupTypeValues.procrastination;
      case CycleGroupType.mixed:
        return CycleGroupTypeValues.mixed;
    }
  }
}
