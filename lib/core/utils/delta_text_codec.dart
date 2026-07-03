/// Converts between plain text and minimal Quill Delta JSON.
///
/// The database schema stores rich-text fields as Quill Delta JSON
/// (`*DeltaJson` columns, plan section 4.9). The full `flutter_quill` rich
/// text editor UI is a later enhancement; for now, forms use plain text
/// fields and this codec keeps the stored format forward-compatible so a
/// real rich text editor can be introduced later without a data migration.
///
/// Decoding is defensive: unparsable/legacy content is returned as-is
/// instead of throwing, per the backward-compatibility rules in plan
/// section 8.2.
library;

import 'dart:convert';

abstract final class DeltaTextCodec {
  static String? encodePlainText(String? text) {
    if (text == null || text.trim().isEmpty) {
      return null;
    }
    return jsonEncode(<Map<String, String>>[
      <String, String>{'insert': '$text\n'},
    ]);
  }

  static String? decodeToPlainText(String? deltaJson) {
    if (deltaJson == null || deltaJson.isEmpty) {
      return null;
    }
    try {
      final dynamic decoded = jsonDecode(deltaJson);
      if (decoded is! List) {
        return deltaJson;
      }
      final StringBuffer buffer = StringBuffer();
      for (final dynamic op in decoded) {
        if (op is Map && op['insert'] is String) {
          buffer.write(op['insert'] as String);
        }
      }
      final String result = buffer.toString().trimRight();
      return result.isEmpty ? null : result;
    } catch (_) {
      return deltaJson;
    }
  }
}
