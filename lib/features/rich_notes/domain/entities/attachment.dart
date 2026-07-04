/// Domain entity for an image attachment (plan sections 4.9 and 8.3).
///
/// Images are stored locally on disk under the app's documents directory.
/// The entity holds metadata and a relative path to the image, which can be
/// resolved to an absolute path when needed by UI or PDF widgets.
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'attachment.freezed.dart';

@freezed
abstract class Attachment with _$Attachment {
  const factory Attachment({
    required String id,
    required String ownerType,
    required String ownerId,
    required String fileName,
    required String relativePath,
    String? mimeType,
    int? fileSizeBytes,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Attachment;
}
