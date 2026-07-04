/// Opens the encrypted SQLCipher-backed database connection.
///
/// This isolates all SQLCipher/native-library wiring so `app_database.dart`
/// and the rest of the app never depend on `sqlite3`/`sqlcipher_flutter_libs`
/// directly (package abstraction rule, plan section 4.15).
library;

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';
import 'package:sqlite3/sqlite3.dart';

import '../constants/app_constants.dart';

/// Opens (creating if necessary) the app's encrypted local database file,
/// protected with the given [passphrase].
QueryExecutor openEncryptedConnection(String passphrase) {
  return LazyDatabase(() async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final File file = File(p.join(directory.path, AppConstants.databaseFileName));

    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();
    }
    open.overrideFor(OperatingSystem.android, openCipherOnAndroid);

    return NativeDatabase.createInBackground(
      file,
      isolateSetup: () async {
        if (Platform.isAndroid) {
          await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();
        }
        open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
      },
      setup: (Database rawDb) {
        rawDb.execute("PRAGMA key = '$passphrase';");
        rawDb.execute('PRAGMA cipher_page_size = 4096;');
        rawDb.execute('PRAGMA foreign_keys = ON;');
      },
    );
  });
}

/// Opens an in-memory database for tests. Not encrypted, since test
/// fixtures do not contain real personal data.
QueryExecutor openTestConnection() {
  return NativeDatabase.memory(
    setup: (Database rawDb) {
      rawDb.execute('PRAGMA foreign_keys = ON;');
    },
  );
}
