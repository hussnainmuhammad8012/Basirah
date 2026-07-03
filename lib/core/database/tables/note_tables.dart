/// Defines the `attachments` table (plan section 8.3 and 4.9).
///
/// Attachments are polymorphic (`ownerType` + `ownerId`) so any feature
/// (goals, requirements, cravings, procrastination, day work entries) can
/// attach images without a dedicated join table per owner. Because the
/// owner varies by type, this table intentionally has no SQL foreign key;
/// integrity is enforced at the repository level instead.
library;

import 'package:drift/drift.dart';

/// Known owner types for attachments. Stored as stable strings.
class AttachmentOwnerTypeValues {
  static const String goal = 'goal';
  static const String requirement = 'requirement';
  static const String dayPlan = 'dayPlan';
  static const String workEntry = 'workEntry';
  static const String cravingEvent = 'cravingEvent';
  static const String cravingCycle = 'cravingCycle';
  static const String procrastinationEvent = 'procrastinationEvent';
  static const String procrastinationCycle = 'procrastinationCycle';
}

@DataClassName('AttachmentRow')
class Attachments extends Table {
  TextColumn get id => text()();

  TextColumn get ownerType => text()();
  TextColumn get ownerId => text()();

  TextColumn get fileName => text()();

  /// Path relative to the app documents directory.
  TextColumn get relativePath => text()();

  TextColumn get mimeType => text().nullable()();
  IntColumn get fileSizeBytes => integer().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
