/// Shared date/time helpers used across features.
///
/// Centralizing these rules avoids subtle timezone/local-date bugs across
/// day planning, cycles, and reports.
library;

import 'package:intl/intl.dart';

abstract final class DateTimeUtils {
  /// Formats a DateTime as "April 12, 2026".
  static String formatDate(DateTime? dateTime) {
    if (dateTime == null) return 'not set';
    return DateFormat('MMMM d, yyyy').format(dateTime.toLocal());
  }

  /// Formats a DateTime as "2:15 PM".
  static String formatTime(DateTime? dateTime) {
    if (dateTime == null) return 'not set';
    return DateFormat('h:mm a').format(dateTime.toLocal());
  }

  /// Formats a DateTime as "April 12, 2026 at 2:15 PM".
  static String formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'not set';
    return DateFormat("MMMM d, yyyy 'at' h:mm a").format(dateTime.toLocal());
  }

  /// Returns the local calendar date (no time component) for [dateTime],
  /// used as the `localDate` key on `day_plans`.
  static DateTime localDateOnly(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, dateTime.day);
  }

  static bool isSameLocalDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static DateTime nowUtc() => DateTime.now().toUtc();

  /// Midnight of the Monday that starts the local week containing
  /// [dateTime]. Used by the metrics dashboard's "This week" section
  /// (plan section 7.11, "Dashboard sections").
  static DateTime startOfWeek(DateTime dateTime) {
    final DateTime dateOnly = localDateOnly(dateTime);
    return dateOnly.subtract(Duration(days: dateOnly.weekday - DateTime.monday));
  }

  /// Midnight of the first day of the local month containing [dateTime].
  static DateTime startOfMonth(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month);
  }
}
