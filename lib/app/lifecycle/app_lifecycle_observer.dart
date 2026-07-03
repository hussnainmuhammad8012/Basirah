/// Observes app lifecycle transitions (foreground/background).
///
/// Currently a lightweight scaffold. Full auto-lock-on-background behavior
/// is scheduled for Phase 9 ("Polish, Accessibility, and Security
/// Hardening") per the implementation plan. See
/// docs/local/ai_handoff_notes.md for current status.
library;

import 'package:flutter/widgets.dart';

typedef AppLifecycleCallback = void Function(AppLifecycleState state);

class AppLifecycleObserver extends WidgetsBindingObserver {
  AppLifecycleObserver({required this.onStateChanged});

  final AppLifecycleCallback onStateChanged;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    onStateChanged(state);
  }
}
