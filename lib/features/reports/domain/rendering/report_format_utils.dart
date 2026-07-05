/// Small formatting helpers shared by every `Build*ReportUseCase`, kept
/// pure and Flutter-independent like the rest of `domain/`.
library;

import '../../../../core/utils/date_time_utils.dart';

abstract final class ReportFormatUtils {
  static String minutes(int? minutes) {
    if (minutes == null) {
      return 'not recorded';
    }
    final int hours = minutes ~/ 60;
    final int remainder = minutes % 60;
    if (hours == 0) {
      return '${minutes}m';
    }
    if (remainder == 0) {
      return '${hours}h';
    }
    return '${hours}h ${remainder}m';
  }

  static String date(DateTime? dateTime) {
    return DateTimeUtils.formatDate(dateTime);
  }

  static String dateTime(DateTime? dateTime) {
    return DateTimeUtils.formatDateTime(dateTime);
  }

  static String percent(double ratio) => '${(ratio * 100).round()}%';

  static String rating(int? rating) => rating == null ? 'not rated' : '$rating/10';

  /// Turns a `camelCase` enum name into "Title Case With Spaces", e.g.
  /// `slightlyAtRisk` -> "Slightly At Risk".
  static String titleCaseFromCamel(String value) {
    if (value.isEmpty) {
      return value;
    }
    final StringBuffer buffer = StringBuffer(value[0].toUpperCase());
    for (int i = 1; i < value.length; i++) {
      final String char = value[i];
      if (char.toUpperCase() == char && char.toLowerCase() != char) {
        buffer.write(' ');
      }
      buffer.write(char);
    }
    return buffer.toString();
  }
}
