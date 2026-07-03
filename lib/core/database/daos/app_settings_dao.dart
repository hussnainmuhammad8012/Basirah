/// Data access object for the `app_settings` key-value table.
///
/// Used for onboarding completion flag, end-of-day time, haptics
/// preference, backup reminder preference, and other simple app-wide
/// settings described in plan section 7.14.
library;

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/backup_tables.dart';

part 'app_settings_dao.g.dart';

@DriftAccessor(tables: <Type>[AppSettings])
class AppSettingsDao extends DatabaseAccessor<AppDatabase>
    with _$AppSettingsDaoMixin {
  AppSettingsDao(super.db);

  Future<String?> getValue(String key) async {
    final AppSettingRow? row =
        await (select(appSettings)..where((AppSettings s) => s.key.equals(key)))
            .getSingleOrNull();
    return row?.valueJson;
  }

  Stream<String?> watchValue(String key) {
    return (select(appSettings)..where((AppSettings s) => s.key.equals(key)))
        .watchSingleOrNull()
        .map((AppSettingRow? row) => row?.valueJson);
  }

  Future<void> setValue(String key, String valueJson) {
    return into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(
        key: key,
        valueJson: valueJson,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }
}
