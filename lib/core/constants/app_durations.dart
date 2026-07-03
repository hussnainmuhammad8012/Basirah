/// Defines shared animation and timer duration constants.
///
/// Animation timings follow section 4.14 (150ms-300ms, subtle transitions).
/// Timer timings follow section 7.7 (90-second urge timer, 15-second
/// intervals).
library;

abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 300);

  /// Duration of the core 90-second urge timer.
  static const Duration urgeTimer = Duration(seconds: 90);

  /// Interval at which the urge timer gives gentle haptic/note feedback.
  static const Duration urgeTimerInterval = Duration(seconds: 15);
}
