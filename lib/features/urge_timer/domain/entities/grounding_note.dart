/// Domain entity for a grounding note shown during the 90-second timer
/// (plan section 7.7, "Grounding notes").
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'grounding_note.freezed.dart';

@freezed
abstract class GroundingNote with _$GroundingNote {
  const factory GroundingNote({
    required String id,
    String? title,
    required String body,
    @Default(true) bool isActive,
    @Default(0) int sortOrder,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _GroundingNote;
}
