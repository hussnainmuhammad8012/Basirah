/// Handles filesystem I/O for image attachments (plan sections 4.9 and 7.13).
///
/// Copies picked image files to the app's secure local documents directory
/// under a dedicated `attachments/` subdirectory, names them uniquely to
/// avoid collisions, resolves local relative paths to absolute ones for
/// UI loading, and manages cleanup when attachments are deleted.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class AttachmentFileService {
  const AttachmentFileService({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  static const String attachmentsFolder = 'attachments';

  /// Resolves the local relative path (e.g., `attachments/unique-id.jpg`)
  /// to an absolute path for loading by UI images.
  Future<String> resolveAbsolutePath(String relativePath) async {
    final Directory docDir = await getApplicationDocumentsDirectory();
    return p.join(docDir.path, relativePath);
  }

  /// Copies a physical file from [sourcePath] to the secure local
  /// documents directory under a unique filename, returning the relative
  /// path for database storage.
  Future<String> copyFileToSecureStorage(String sourcePath) async {
    final File sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw FileSystemException('Source file does not exist', sourcePath);
    }

    final Directory docDir = await getApplicationDocumentsDirectory();
    final Directory attachmentsDir = Directory(p.join(docDir.path, attachmentsFolder));
    if (!await attachmentsDir.exists()) {
      await attachmentsDir.create(recursive: true);
    }

    final String extension = p.extension(sourcePath);
    final String uniqueName = '${_uuid.v4()}$extension';
    final String destinationPath = p.join(attachmentsDir.path, uniqueName);

    await sourceFile.copy(destinationPath);
    return p.join(attachmentsFolder, uniqueName);
  }

  /// Deletes a physical file from local documents storage given its relative path.
  Future<void> deleteFile(String relativePath) async {
    try {
      final String absolutePath = await resolveAbsolutePath(relativePath);
      final File file = File(absolutePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup; do not let file deletion errors crash the flow.
    }
  }

  /// Returns the absolute path of the attachments directory.
  Future<String> getAttachmentsDirectoryPath() async {
    final Directory docDir = await getApplicationDocumentsDirectory();
    return p.join(docDir.path, attachmentsFolder);
  }
}
