/// Small formatting helpers shared by every `Build*ReportUseCase`, kept
/// pure and Flutter-independent like the rest of `domain/`.
library;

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
    if (dateTime == null) {
      return 'not set';
    }
    final DateTime local = dateTime.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)}';
  }

  static String dateTime(DateTime? dateTime) {
    if (dateTime == null) {
      return 'not set';
    }
    final DateTime local = dateTime.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${date(dateTime)} ${two(local.hour)}:${two(local.minute)}';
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
