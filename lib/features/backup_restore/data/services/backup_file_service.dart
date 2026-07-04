/// Builds and reads the `.basirahbackup` zip container (plan section
/// 4.11, "Internal backup contents"): `manifest.json`, encrypted
/// `database.sqlite.enc`, and `version.txt`.
///
/// An `attachments/` directory is part of the planned format but is
/// intentionally omitted for now: the `attachments` table exists in the
/// schema, but no feature in this codebase currently writes to it (see
/// docs/local/ai_handoff_notes.md), so there is nothing to include yet.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../../../core/constants/app_constants.dart';

class ExtractedBackupPackage {
  const ExtractedBackupPackage({
    required this.manifest,
    required this.encryptedDatabaseBytes,
    this.attachments = const {},
  });

  final Map<String, dynamic> manifest;
  final Uint8List encryptedDatabaseBytes;
  final Map<String, Uint8List> attachments;

  int get backupFormatVersion => manifest['backupFormatVersion'] as int? ?? 0;
  int get databaseSchemaVersion => manifest['databaseSchemaVersion'] as int? ?? 0;
  DateTime? get createdAt =>
      manifest['createdAt'] == null ? null : DateTime.tryParse(manifest['createdAt'] as String);
}

class BackupFileService {
  const BackupFileService();

  static const String _manifestEntry = 'manifest.json';
  static const String _databaseEntry = 'database.sqlite.enc';
  static const String _versionEntry = 'version.txt';

  Uint8List buildPackage({
    required Uint8List encryptedDatabaseBytes,
    required int databaseSchemaVersion,
    Map<String, Uint8List> attachments = const {},
  }) {
    final Map<String, dynamic> manifest = <String, dynamic>{
      'app': AppConstants.appName,
      'backupFormatVersion': AppConstants.backupFormatVersion,
      'databaseSchemaVersion': databaseSchemaVersion,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'containsAttachments': attachments.isNotEmpty,
    };

    final List<int> manifestBytes = utf8.encode(jsonEncode(manifest));
    final List<int> versionBytes = utf8.encode(AppConstants.backupFormatVersion.toString());

    final Archive archive = Archive()
      ..addFile(ArchiveFile(_manifestEntry, manifestBytes.length, manifestBytes))
      ..addFile(
        ArchiveFile(_databaseEntry, encryptedDatabaseBytes.length, encryptedDatabaseBytes),
      )
      ..addFile(ArchiveFile(_versionEntry, versionBytes.length, versionBytes));

    for (final MapEntry<String, Uint8List> entry in attachments.entries) {
      archive.addFile(ArchiveFile(entry.key, entry.value.length, entry.value));
    }

    final List<int>? zipBytes = ZipEncoder().encode(archive);
    if (zipBytes == null) {
      throw StateError('Failed to build the backup archive.');
    }
    return Uint8List.fromList(zipBytes);
  }

  ExtractedBackupPackage extractPackage(Uint8List zipBytes) {
    final Archive archive = ZipDecoder().decodeBytes(zipBytes);

    final ArchiveFile manifestFile = _requireFile(archive, _manifestEntry);
    final ArchiveFile databaseFile = _requireFile(archive, _databaseEntry);

    final String manifestJson = utf8.decode(manifestFile.content as List<int>);
    final Map<String, dynamic> manifest = jsonDecode(manifestJson) as Map<String, dynamic>;

    final Map<String, Uint8List> attachments = <String, Uint8List>{};
    for (final ArchiveFile file in archive.files) {
      if (file.name.startsWith('attachments/')) {
        attachments[file.name] = Uint8List.fromList(file.content as List<int>);
      }
    }

    return ExtractedBackupPackage(
      manifest: manifest,
      encryptedDatabaseBytes: Uint8List.fromList(databaseFile.content as List<int>),
      attachments: attachments,
    );
  }

  ArchiveFile _requireFile(Archive archive, String name) {
    for (final ArchiveFile file in archive.files) {
      if (file.name == name) {
        return file;
      }
    }
    throw FormatException('Backup file is missing "$name" — it may be corrupted or not a Basirah backup.');
  }
}
