/// Controls secure-screen behavior (hiding app content in the recents/
/// app-switcher preview and blocking screenshots) via a small native
/// platform channel, per plan section 4.12 ("Additional Android
/// privacy") and 7.14 ("hide app preview").
///
/// Android: toggles `WindowManager.LayoutParams.FLAG_SECURE` on the
/// activity window (see `android/app/.../MainActivity.kt`).
/// iOS: not implemented (no direct FLAG_SECURE equivalent without a
/// custom overlay view); calls are safely ignored. Documented as a known
/// gap in docs/local/ai_handoff_notes.md.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class PrivacyScreenService {
  const PrivacyScreenService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('basirah/privacy_screen');

  final MethodChannel _channel;

  Future<void> setSecureScreenEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<void>('setSecureFlag', <String, bool>{'enabled': enabled});
    } catch (error) {
      // Best-effort: never let a missing platform implementation (iOS,
      // desktop, tests) crash the app or block a settings toggle.
      debugPrint('PrivacyScreenService: setSecureScreenEnabled failed: $error');
    }
  }
}
