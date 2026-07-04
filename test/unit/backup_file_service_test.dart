/// Unit tests for [BackupFileService] (plan sections 4.11 and 18).
library;

import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:basirah/core/constants/app_constants.dart';
import 'package:basirah/features/backup_restore/data/services/backup_file_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const BackupFileService service = BackupFileService();

  test('buildPackage then extractPackage round-trips the encrypted database bytes', () {
    final Uint8List fakeEncryptedDb = Uint8List.fromList(List<int>.generate(64, (int i) => i));

    final Uint8List package = service.buildPackage(
      encryptedDatabaseBytes: fakeEncryptedDb,
      databaseSchemaVersion: 1,
    );

    final ExtractedBackupPackage extracted = service.extractPackage(package);

    expect(extracted.encryptedDatabaseBytes, fakeEncryptedDb);
    expect(extracted.backupFormatVersion, AppConstants.backupFormatVersion);
    expect(extracted.databaseSchemaVersion, 1);
    expect(extracted.createdAt, isNotNull);
    expect(extracted.manifest['app'], AppConstants.appName);
    expect(extracted.manifest['containsAttachments'], isFalse);
  });

  test('extractPackage throws a FormatException for a zip missing manifest.json', () {
    final Archive archiveWithoutManifest = Archive()
      ..addFile(ArchiveFile('version.txt', 1, <int>[49]));
    final List<int>? zipBytes = ZipEncoder().encode(archiveWithoutManifest);

    expect(
      () => service.extractPackage(Uint8List.fromList(zipBytes!)),
      throwsA(isA<FormatException>()),
    );
  });

  test('buildPackage supports an empty (zero-byte) encrypted database payload', () {
    final Uint8List package = service.buildPackage(
      encryptedDatabaseBytes: Uint8List(0),
      databaseSchemaVersion: 1,
    );
    final ExtractedBackupPackage extracted = service.extractPackage(package);
    expect(extracted.encryptedDatabaseBytes, isEmpty);
  });

  test('extractPackage throws for bytes that are not a valid zip archive', () {
    final Uint8List notAZip = Uint8List.fromList(<int>[1, 2, 3, 4, 5]);

    expect(() => service.extractPackage(notAZip), throwsA(anything));
  });
}
