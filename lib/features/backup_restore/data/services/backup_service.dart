/// Orchestrates the full backup/restore flow (plan section 7.13):
/// create an encrypted `.basirahbackup` package from the live database,
/// and restore the live database from one.
///
/// Kept out of `domain/` because every step here is I/O (filesystem,
/// SQLCipher, the OS share sheet) rather than a business rule — the same
/// reasoning documented in `reports/data/services/report_export_service.dart`.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/security/encryption_key_service.dart';
import '../../../../core/utils/id_generator.dart';
import 'backup_crypto_service.dart';
import 'backup_file_service.dart';
import 'sqlcipher_export_service.dart';

/// Thrown for any expected/user-facing backup or restore failure (wrong
/// passphrase, corrupted file, unsupported version, failed integrity
/// check). The presentation layer shows [message] directly.
class BackupOperationException implements Exception {
  const BackupOperationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Lightweight summary shown to the user before committing to a restore.
class BackupPreview {
  const BackupPreview({
    required this.backupFormatVersion,
    required this.databaseSchemaVersion,
    required this.createdAt,
  });

  final int backupFormatVersion;
  final int databaseSchemaVersion;
  final DateTime? createdAt;
}

class BackupService {
  BackupService({
    required AppDatabase database,
    required EncryptionKeyService encryptionKeyService,
    BackupCryptoService cryptoService = const BackupCryptoService(),
    BackupFileService fileService = const BackupFileService(),
  })  : _database = database,
        _encryptionKeyService = encryptionKeyService,
        _cryptoService = cryptoService,
        _fileService = fileService;

  final AppDatabase _database;
  final EncryptionKeyService _encryptionKeyService;
  final BackupCryptoService _cryptoService;
  final BackupFileService _fileService;

  Future<String> _liveDatabasePath() async {
    final Directory dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, AppConstants.databaseFileName);
  }

  String backupFileName(DateTime at) {
    String pad(int v) => v.toString().padLeft(2, '0');
    final String stamp =
        '${at.year}-${pad(at.month)}-${pad(at.day)}-${pad(at.hour)}-${pad(at.minute)}';
    return 'basirah-backup-$stamp.${AppConstants.backupFileExtension}';
  }

  /// Builds a complete, encrypted `.basirahbackup` package from the live
  /// database, protected with [passphrase]. Does not write it anywhere;
  /// call [sharePackage] (or write it yourself) with the result.
  Future<Uint8List> createBackupPackage({required String passphrase}) async {
    if (passphrase.trim().isEmpty) {
      throw const BackupOperationException('Choose a backup passphrase first.');
    }

    // Flush any WAL contents into the main database file so the export
    // below sees a fully up-to-date, consistent copy.
    await _database.customStatement('PRAGMA wal_checkpoint(FULL);');

    final String liveDbPath = await _liveDatabasePath();
    final Directory tempDir = await getTemporaryDirectory();
    final String plainPath = p.join(tempDir.path, 'basirah_export_${IdGenerator.newId()}.sqlite');
    final File plainFile = File(plainPath);

    try {
      final String devicePassphrase = await _encryptionKeyService.getOrCreateDatabaseKey();
      await SqlCipherExportService.exportToPlaintext(
        encryptedDbPath: liveDbPath,
        devicePassphrase: devicePassphrase,
        plainOutputPath: plainPath,
      );

      final Uint8List plainBytes = await plainFile.readAsBytes();
      final Uint8List encryptedBytes = await _cryptoService.encrypt(plainBytes, passphrase);

      // Fetch all local physical attachment files and load their byte arrays
      final Directory documentsDir = await getApplicationDocumentsDirectory();
      final Directory attachmentsDir = Directory(p.join(documentsDir.path, 'attachments'));
      final Map<String, Uint8List> attachments = <String, Uint8List>{};
      if (await attachmentsDir.exists()) {
        await for (final FileSystemEntity entity in attachmentsDir.list(recursive: true)) {
          if (entity is File) {
            final String relativeKey = 'attachments/${p.basename(entity.path)}';
            attachments[relativeKey] = await entity.readAsBytes();
          }
        }
      }

      return _fileService.buildPackage(
        encryptedDatabaseBytes: encryptedBytes,
        databaseSchemaVersion: _database.schemaVersion,
        attachments: attachments,
      );
    } catch (error) {
      throw BackupOperationException('Could not create the backup: $error');
    } finally {
      if (await plainFile.exists()) {
        await plainFile.delete();
      }
    }
  }

  /// Writes [package] to a temporary file and opens the OS share sheet so
  /// the user can save it wherever they choose (Files app, email, Drive,
  /// etc.) — the same "user-controlled destination" pattern used for
  /// report exports.
  Future<void> sharePackage(Uint8List package, {required String fileName}) async {
    final Directory dir = await getTemporaryDirectory();
    final File file = File(p.join(dir.path, fileName));
    await file.writeAsBytes(package, flush: true);
    await Share.shareXFiles(<XFile>[XFile(file.path)], subject: 'Basirah backup');
  }

  /// Reads only the manifest of a backup package, without decrypting the
  /// database, so the UI can show a summary before asking for a
  /// passphrase and committing to a restore.
  BackupPreview previewPackage(Uint8List package) {
    try {
      final ExtractedBackupPackage extracted = _fileService.extractPackage(package);
      return BackupPreview(
        backupFormatVersion: extracted.backupFormatVersion,
        databaseSchemaVersion: extracted.databaseSchemaVersion,
        createdAt: extracted.createdAt,
      );
    } on FormatException catch (error) {
      throw BackupOperationException(error.message);
    } catch (error) {
      throw BackupOperationException('This file is not a valid Basirah backup ($error).');
    }
  }

  /// Restores the live database from [package], protected with
  /// [passphrase].
  ///
  /// Steps (plan section 7.13, "Restore flow"): validate the manifest,
  /// decrypt, check integrity, keep a safety copy of the current database,
  /// then replace it. The caller is responsible for restarting the app's
  /// database connection afterwards (see `app/restart_widget.dart`) —
  /// this method only touches files on disk.
  Future<void> restoreFromPackage({
    required Uint8List package,
    required String passphrase,
  }) async {
    final ExtractedBackupPackage extracted = _fileService.extractPackage(package);

    if (extracted.backupFormatVersion > AppConstants.backupFormatVersion) {
      throw const BackupOperationException(
        'This backup was created by a newer version of Basirah and cannot be restored here.',
      );
    }

    final Directory tempDir = await getTemporaryDirectory();
    final String restoredPlainPath =
        p.join(tempDir.path, 'basirah_restore_${IdGenerator.newId()}.sqlite');
    final File restoredPlainFile = File(restoredPlainPath);

    try {
      final Uint8List plainBytes;
      try {
        plainBytes = await _cryptoService.decrypt(extracted.encryptedDatabaseBytes, passphrase);
      } on SecretBoxAuthenticationError {
        throw const BackupOperationException(
          'Incorrect passphrase, or the backup file is corrupted.',
        );
      }

      await restoredPlainFile.writeAsBytes(plainBytes, flush: true);

      final bool integrityOk =
          await SqlCipherExportService.checkPlaintextIntegrity(restoredPlainPath);
      if (!integrityOk) {
        throw const BackupOperationException(
          'The backup file did not pass its integrity check and was not restored.',
        );
      }

      await _database.customStatement('PRAGMA wal_checkpoint(FULL);');
      await _database.close();

      final String liveDbPath = await _liveDatabasePath();
      await _moveLiveDatabaseToSafetyCopy(liveDbPath);

      final String newEncryptedPath = '$liveDbPath.restoring';
      final File newEncryptedFile = File(newEncryptedPath);
      if (await newEncryptedFile.exists()) {
        await newEncryptedFile.delete();
      }

      final String devicePassphrase = await _encryptionKeyService.getOrCreateDatabaseKey();
      await SqlCipherExportService.importFromPlaintext(
        plainInputPath: restoredPlainPath,
        devicePassphrase: devicePassphrase,
        encryptedOutputPath: newEncryptedPath,
      );

      await newEncryptedFile.rename(liveDbPath);

      // Clean restore the attachments folder from the zip package
      final Directory documentsDir = await getApplicationDocumentsDirectory();
      final Directory attachmentsDir = Directory(p.join(documentsDir.path, 'attachments'));
      if (await attachmentsDir.exists()) {
        await attachmentsDir.delete(recursive: true);
      }
      await attachmentsDir.create(recursive: true);

      if (extracted.attachments.isNotEmpty) {
        for (final MapEntry<String, Uint8List> entry in extracted.attachments.entries) {
          final String targetPath = p.join(documentsDir.path, entry.key);
          final File targetFile = File(targetPath);
          await targetFile.parent.create(recursive: true);
          await targetFile.writeAsBytes(entry.value, flush: true);
        }
      }
    } on BackupOperationException {
      rethrow;
    } catch (error) {
      throw BackupOperationException('Could not restore the backup: $error');
    } finally {
      if (await restoredPlainFile.exists()) {
        await restoredPlainFile.delete();
      }
    }
  }

  /// Moves the current live database (and its WAL/SHM sidecar files, if
  /// present) into a `safety_backups/` folder before a restore replaces
  /// it, per plan section 7.13 ("App creates safety copy of current
  /// state").
  Future<void> _moveLiveDatabaseToSafetyCopy(String liveDbPath) async {
    final File liveFile = File(liveDbPath);
    if (!await liveFile.exists()) {
      return;
    }

    final Directory documentsDir = await getApplicationDocumentsDirectory();
    final Directory safetyDir = Directory(p.join(documentsDir.path, 'safety_backups'));
    if (!await safetyDir.exists()) {
      await safetyDir.create(recursive: true);
    }

    final String stamp = DateTime.now().toUtc().millisecondsSinceEpoch.toString();
    final String baseName = p.basename(liveDbPath);

    for (final String suffix in <String>['', '-wal', '-shm']) {
      final File source = File('$liveDbPath$suffix');
      if (await source.exists()) {
        await source.rename(p.join(safetyDir.path, '$baseName$suffix.pre-restore-$stamp'));
      }
    }

    // Copy attachments folder to safety copy as well to avoid loss of photos
    final Directory attachmentsDir = Directory(p.join(documentsDir.path, 'attachments'));
    if (await attachmentsDir.exists()) {
      final Directory safetyAttachmentsDir =
          Directory(p.join(safetyDir.path, 'attachments.pre-restore-$stamp'));
      await safetyAttachmentsDir.create(recursive: true);
      await for (final FileSystemEntity entity in attachmentsDir.list(recursive: true)) {
        if (entity is File) {
          final String fileName = p.basename(entity.path);
          await entity.copy(p.join(safetyAttachmentsDir.path, fileName));
        }
      }
    }
  }
}
