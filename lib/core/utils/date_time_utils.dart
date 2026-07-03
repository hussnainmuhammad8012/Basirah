/// Shared date/time helpers used across features.
///
/// Centralizing these rules avoids subtle timezone/local-date bugs across
/// day planning, cycles, and reports.
library;

abstract final class DateTimeUtils {
  /// Returns the local calendar date (no time component) for [dateTime],
  /// used as the `localDate` key on `day_plans`.
  static DateTime localDateOnly(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, dateTime.day);
  }

  static bool isSameLocalDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static DateTime nowUtc() => DateTime.now().toUtc();
}
