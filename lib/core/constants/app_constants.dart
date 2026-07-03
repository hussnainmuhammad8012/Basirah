/// Defines app-wide constants that are not tied to a single feature.
///
/// These values represent product decisions from the implementation plan
/// (app name, database file name, current schema/backup format versions).
/// Update the version constants only alongside a documented schema/backup
/// change (see docs/local/module_docs/database.md).
library;

abstract final class AppConstants {
  static const String appName = 'Basirah';
  static const String appSlogan = 'See. Debug. Rewire.';

  /// File name of the encrypted local Drift/SQLCipher database.
  static const String databaseFileName = 'basirah.sqlite';

  /// Secure-storage key under which the random database encryption
  /// passphrase is stored (Android Keystore / iOS Keychain backed).
  static const String secureStorageDbKeyName = 'basirah_db_encryption_key';

  /// Current backup file format version. This is independent from the
  /// database schema version (see plan section 8.2, "Backup compatibility").
  static const int backupFormatVersion = 1;

  /// File extension used for exported encrypted backups.
  static const String backupFileExtension = 'basirahbackup';
}
