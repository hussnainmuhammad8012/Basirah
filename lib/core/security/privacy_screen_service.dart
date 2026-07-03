/// Placeholder for secure-screen behavior (hiding app content in the
/// recents/app-switcher preview and blocking screenshots when enabled).
///
/// Implementing `FLAG_SECURE` on Android requires a small platform channel
/// or a dedicated plugin. This is scheduled for Phase 9 ("Polish,
/// Accessibility, and Security Hardening"). Tracked in
/// docs/local/ai_handoff_notes.md.
library;

class PrivacyScreenService {
  const PrivacyScreenService();

  Future<void> setSecureScreenEnabled(bool enabled) async {
    // TODO(phase-9): implement native FLAG_SECURE toggle for Android and
    // the iOS equivalent screenshot-blocking behavior.
  }
}
