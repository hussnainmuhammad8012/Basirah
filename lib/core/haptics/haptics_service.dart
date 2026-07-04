/// Wraps the `vibration` package behind an app-owned service, per the
/// package abstraction rule (plan section 4.15).
///
/// Basirah only uses haptics for the 90-second urge timer (start pulse,
/// interval ticks, completion pulse) per plan section 7.7. Every call is
/// best-effort: a device with no vibrator, a denied permission, or a
/// plugin failure must never crash or block the timer.
library;

import 'package:vibration/vibration.dart';

class HapticsService {
  /// Short confirmation pulse, used when the timer starts.
  Future<void> startPulse() => _vibrate(const <int>[0, 60]);

  /// Subtle pulse used every interval (plan section 7.7: every 15 seconds)
  /// while the timer runs.
  Future<void> tickPulse() => _vibrate(const <int>[0, 40]);

  /// A slightly longer, double pulse used when the countdown completes.
  Future<void> completionPulse() => _vibrate(const <int>[0, 80, 80, 80]);

  Future<void> _vibrate(List<int> pattern) async {
    try {
      final bool hasVibrator = await Vibration.hasVibrator();
      if (!hasVibrator) {
        return;
      }
      await Vibration.vibrate(pattern: pattern);
    } catch (_) {
      // Haptics are a convenience; never let a vibration failure affect
      // timer state or app stability.
    }
  }
}
