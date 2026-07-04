/// Shared test helpers.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Widget tests that watch several Drift-backed Riverpod streams (directly
/// or transitively) can trip flutter_test's "pending timer" invariant
/// check at teardown: Drift schedules a zero-duration internal timer when
/// a stream query is cancelled, and if several `StreamProvider`s get
/// disposed at once (e.g. when `ProviderScope` itself is torn down), that
/// timer can fire *after* the framework's own teardown check runs.
///
/// Calling this at the end of such a test proactively disposes the widget
/// tree (and therefore every provider) within the test body, then pumps
/// once more so any resulting cleanup timers fire before teardown.
Future<void> flushPendingDriftTimers(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 100));
}
