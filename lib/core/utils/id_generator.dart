/// Generates stable unique text IDs for database rows.
///
/// The plan requires UUID/text primary keys (section 8.1) to make backup
/// merging and future sync safer than auto-increment integers.
library;

import 'package:uuid/uuid.dart';

abstract final class IdGenerator {
  static const Uuid _uuid = Uuid();

  static String newId() => _uuid.v4();
}
