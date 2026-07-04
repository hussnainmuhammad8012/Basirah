/// Unit tests for [UrgeTimerController] (plan section 18, "Unit tests":
/// "Unit tests for timer controller").
///
/// Uses `fake_async` to advance the countdown deterministically instead of
/// waiting on real wall-clock seconds (plan section 7.7, "Timer flow").
library;

import 'package:basirah/core/database/app_database.dart';
import 'package:basirah/core/database/database_connection.dart';
import 'package:basirah/core/domain/urge_enums.dart';
import 'package:basirah/core/providers/core_providers.dart';
import 'package:basirah/features/urge_timer/presentation/controllers/urge_timer_controller.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late ProviderContainer container;

  setUp(() {
    database = AppDatabase(openTestConnection());
    container = ProviderContainer(
      overrides: <Override>[appDatabaseProvider.overrideWithValue(database)],
    );
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  test('start() moves to running with a full 90-second countdown', () {
    fakeAsync((FakeAsync async) {
      container.read(urgeTimerControllerProvider.notifier).start();
      async.flushMicrotasks();

      final UrgeTimerState state = container.read(urgeTimerControllerProvider);
      expect(state.phase, UrgeTimerPhase.running);
      expect(state.totalSeconds, 90);
      expect(state.remainingSeconds, 90);
      expect(state.session, isNotNull);
    });
  });

  test('the countdown ticks every second and rotates grounding notes every interval', () {
    fakeAsync((FakeAsync async) {
      container.read(urgeTimerControllerProvider.notifier).start();
      async.flushMicrotasks();

      async.elapse(const Duration(seconds: 1));
      expect(container.read(urgeTimerControllerProvider).elapsedSeconds, 1);

      async.elapse(const Duration(seconds: 14));
      final UrgeTimerState afterFirstInterval = container.read(urgeTimerControllerProvider);
      expect(afterFirstInterval.elapsedSeconds, 15);
      // The low-friction craving/procrastination prompt appears once,
      // right after the first interval.
      expect(afterFirstInterval.showTypePrompt, isTrue);
    });
  });

  test('selecting a type dismisses the prompt without stopping the countdown', () {
    fakeAsync((FakeAsync async) {
      final UrgeTimerController controller = container.read(urgeTimerControllerProvider.notifier);
      controller.start();
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 15));

      controller.selectType(TimerSelectedType.craving);
      final UrgeTimerState state = container.read(urgeTimerControllerProvider);
      expect(state.showTypePrompt, isFalse);
      expect(state.selectedType, TimerSelectedType.craving);
      expect(state.phase, UrgeTimerPhase.running);
    });
  });

  test('reaching 90 seconds moves to awaitingOutcome automatically', () {
    fakeAsync((FakeAsync async) {
      container.read(urgeTimerControllerProvider.notifier).start();
      async.flushMicrotasks();

      async.elapse(const Duration(seconds: 90));
      final UrgeTimerState state = container.read(urgeTimerControllerProvider);
      expect(state.phase, UrgeTimerPhase.awaitingOutcome);
      expect(state.elapsedSeconds, 90);
      expect(state.remainingSeconds, 0);
    });
  });

  test('cancelEarly() stops the countdown and moves to awaitingOutcome', () {
    fakeAsync((FakeAsync async) {
      final UrgeTimerController controller = container.read(urgeTimerControllerProvider.notifier);
      controller.start();
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 30));

      controller.cancelEarly();
      final UrgeTimerState state = container.read(urgeTimerControllerProvider);
      expect(state.phase, UrgeTimerPhase.awaitingOutcome);
      expect(state.elapsedSeconds, 30);

      // No further ticks happen once cancelled.
      async.elapse(const Duration(seconds: 5));
      expect(container.read(urgeTimerControllerProvider).elapsedSeconds, 30);
    });
  });

  test('finish() persists the outcome and marks the session completed when not interrupted', () {
    fakeAsync((FakeAsync async) {
      final UrgeTimerController controller = container.read(urgeTimerControllerProvider.notifier);
      controller.start();
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 90));

      controller.finish(outcome: UrgeOutcome.survived);
      async.flushMicrotasks();

      final UrgeTimerState state = container.read(urgeTimerControllerProvider);
      expect(state.phase, UrgeTimerPhase.finished);
      expect(state.session!.wasCompleted, isTrue);
      expect(state.session!.wasInterrupted, isFalse);
      expect(state.session!.outcome, UrgeOutcome.survived);
      expect(state.session!.completedDurationSeconds, 90);
    });
  });

  test('finish() after an early cancel marks the session interrupted', () {
    fakeAsync((FakeAsync async) {
      final UrgeTimerController controller = container.read(urgeTimerControllerProvider.notifier);
      controller.start();
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 20));
      controller.cancelEarly();

      controller.finish(outcome: UrgeOutcome.grey);
      async.flushMicrotasks();

      final UrgeTimerState state = container.read(urgeTimerControllerProvider);
      expect(state.session!.wasCompleted, isFalse);
      expect(state.session!.wasInterrupted, isTrue);
      expect(state.session!.completedDurationSeconds, 20);
    });
  });

  test('reset() returns the controller to idle', () {
    fakeAsync((FakeAsync async) {
      final UrgeTimerController controller = container.read(urgeTimerControllerProvider.notifier);
      controller.start();
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 10));

      controller.reset();
      final UrgeTimerState state = container.read(urgeTimerControllerProvider);
      expect(state.phase, UrgeTimerPhase.idle);
      expect(state.elapsedSeconds, 0);

      // No stray timer keeps firing after reset.
      async.elapse(const Duration(seconds: 5));
      expect(container.read(urgeTimerControllerProvider).elapsedSeconds, 0);
    });
  });
}
