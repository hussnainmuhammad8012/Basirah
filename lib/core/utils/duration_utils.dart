/// Shared duration formatting helpers used across features.
library;

abstract final class DurationUtils {
  /// Formats a duration in minutes as `"1h 20m"` / `"45m"` for display in
  /// reports, metrics, and work entry summaries.
  static String formatMinutes(int totalMinutes) {
    if (totalMinutes <= 0) {
      return '0m';
    }
    final int hours = totalMinutes ~/ 60;
    final int minutes = totalMinutes % 60;
    if (hours == 0) {
      return '${minutes}m';
    }
    if (minutes == 0) {
      return '${hours}h';
    }
    return '${hours}h ${minutes}m';
  }

  static String formatSeconds(int totalSeconds) {
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
