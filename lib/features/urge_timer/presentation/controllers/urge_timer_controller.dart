/// Drives the 90-second urge timer countdown (plan section 7.7, "Timer
/// flow").
///
/// Kept deliberately simple: one [Timer.periodic] ticking every second,
/// with grounding-note rotation and haptic pulses every
/// `AppDurations.urgeTimerInterval` (15s). The low-friction
/// craving/procrastination prompt appears once, after the first interval,
/// and never blocks the countdown (plan section 7.7, "Important UX
/// decision").
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_durations.dart';
import '../../../../core/constants/app_settings_keys.dart';
import '../../../../core/domain/urge_enums.dart';
import '../../../../core/providers/core_providers.dart';
import '../../domain/entities/grounding_note.dart';
import '../../domain/entities/urge_timer_session.dart';
import '../../domain/repositories/urge_timer_repository.dart';
import '../../domain/usecases/complete_urge_timer_session_usecase.dart';
import '../../domain/usecases/start_urge_timer_session_usecase.dart';
import 'urge_timer_providers.dart';

enum UrgeTimerPhase { idle, running, awaitingOutcome, finished }

class UrgeTimerState {
  const UrgeTimerState({
    this.phase = UrgeTimerPhase.idle,
    this.session,
    this.elapsedSeconds = 0,
    this.totalSeconds = 90,
    this.notes = const <GroundingNote>[],
    this.currentNoteIndex = 0,
    this.initialIntensity,
    this.midIntensity,
    this.finalIntensity,
    this.selectedType,
    this.showTypePrompt = false,
    this.outcome,
  });

  final UrgeTimerPhase phase;
  final UrgeTimerSession? session;
  final int elapsedSeconds;
  final int totalSeconds;
  final List<GroundingNote> notes;
  final int currentNoteIndex;
  final int? initialIntensity;
  final int? midIntensity;
  final int? finalIntensity;
  final TimerSelectedType? selectedType;
  final bool showTypePrompt;
  final UrgeOutcome? outcome;

  int get remainingSeconds => (totalSeconds - elapsedSeconds).clamp(0, totalSeconds);

  GroundingNote? get currentNote => notes.isEmpty ? null : notes[currentNoteIndex % notes.length];

  UrgeTimerState copyWith({
    UrgeTimerPhase? phase,
    UrgeTimerSession? session,
    int? elapsedSeconds,
    List<GroundingNote>? notes,
    int? currentNoteIndex,
    int? initialIntensity,
    int? midIntensity,
    int? finalIntensity,
    TimerSelectedType? selectedType,
    bool? showTypePrompt,
    UrgeOutcome? outcome,
  }) {
    return UrgeTimerState(
      phase: phase ?? this.phase,
      session: session ?? this.session,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      totalSeconds: totalSeconds,
      notes: notes ?? this.notes,
      currentNoteIndex: currentNoteIndex ?? this.currentNoteIndex,
      initialIntensity: initialIntensity ?? this.initialIntensity,
      midIntensity: midIntensity ?? this.midIntensity,
      finalIntensity: finalIntensity ?? this.finalIntensity,
      selectedType: selectedType ?? this.selectedType,
      showTypePrompt: showTypePrompt ?? this.showTypePrompt,
      outcome: outcome ?? this.outcome,
    );
  }
}

class UrgeTimerController extends StateNotifier<UrgeTimerState> {
  UrgeTimerController(this._ref) : super(const UrgeTimerState());

  final Ref _ref;
  Timer? _ticker;
  final int _intervalSeconds = AppDurations.urgeTimerInterval.inSeconds;

  /// Read once per session start from Settings (plan section 7.14,
  /// "Timer"): haptics on/off and whether the 15-second interval should
  /// rotate grounding notes / pulse at all. The countdown itself always
  /// runs the full 90 seconds regardless of these preferences.
  bool _hapticsEnabled = true;
  bool _intervalFeedbackEnabled = true;

  Future<void> start() async {
    if (state.phase == UrgeTimerPhase.running) {
      return;
    }
    final StartUrgeTimerSessionUseCase startUseCase =
        _ref.read(startUrgeTimerSessionUseCaseProvider);
    final UrgeTimerSession session = await startUseCase();
    final List<GroundingNote> notes = await _ref.read(activeGroundingNotesProvider.future);

    final appSettingsDao = _ref.read(appSettingsDaoProvider);
    _hapticsEnabled =
        await appSettingsDao.getValue(AppSettingsKeys.hapticsEnabled) != 'false';
    _intervalFeedbackEnabled =
        await appSettingsDao.getValue(AppSettingsKeys.timerIntervalTicksEnabled) != 'false';

    state = UrgeTimerState(
      phase: UrgeTimerPhase.running,
      session: session,
      totalSeconds: AppDurations.urgeTimer.inSeconds,
      notes: notes,
    );

    if (_hapticsEnabled) {
      unawaited(_ref.read(hapticsServiceProvider).startPulse());
    }

    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void _onTick() {
    if (state.phase != UrgeTimerPhase.running) {
      return;
    }
    final int elapsed = state.elapsedSeconds + 1;

    if (elapsed >= state.totalSeconds) {
      state = state.copyWith(elapsedSeconds: state.totalSeconds);
      _completeCountdown();
      return;
    }

    final bool isFifteenSecondMark = elapsed % _intervalSeconds == 0;
    int nextNoteIndex = state.currentNoteIndex;
    bool shouldPromptType = state.showTypePrompt;

    if (isFifteenSecondMark) {
      // The low-friction type prompt is core timer behavior (plan section
      // 7.7) and always fires; only the haptic pulse and note rotation are
      // gated by the "15-second interval feedback" setting.
      if (_intervalFeedbackEnabled) {
        if (_hapticsEnabled) {
          unawaited(_ref.read(hapticsServiceProvider).tickPulse());
        }
        if (state.notes.isNotEmpty) {
          nextNoteIndex = (state.currentNoteIndex + 1) % state.notes.length;
        }
      }
      if (elapsed == _intervalSeconds && state.selectedType == null) {
        shouldPromptType = true;
      }
    }

    state = state.copyWith(
      elapsedSeconds: elapsed,
      currentNoteIndex: nextNoteIndex,
      showTypePrompt: shouldPromptType,
    );
  }

  void _completeCountdown() {
    _ticker?.cancel();
    if (_hapticsEnabled) {
      unawaited(_ref.read(hapticsServiceProvider).completionPulse());
    }
    state = state.copyWith(phase: UrgeTimerPhase.awaitingOutcome, showTypePrompt: false);
  }

  /// Stops the countdown early. The session is still persisted, marked as
  /// interrupted, and the user can still classify what happened.
  void cancelEarly() {
    if (state.phase != UrgeTimerPhase.running) {
      return;
    }
    _ticker?.cancel();
    state = state.copyWith(phase: UrgeTimerPhase.awaitingOutcome, showTypePrompt: false);
  }

  void selectType(TimerSelectedType type) {
    state = state.copyWith(selectedType: type, showTypePrompt: false);
  }

  void dismissTypePrompt() {
    state = state.copyWith(showTypePrompt: false);
  }

  void recordIntensity({int? initial, int? mid, int? finalValue}) {
    state = state.copyWith(
      initialIntensity: initial ?? state.initialIntensity,
      midIntensity: mid ?? state.midIntensity,
      finalIntensity: finalValue ?? state.finalIntensity,
    );
  }

  /// Persists the final outcome and returns the saved session so the
  /// caller can navigate to a craving/procrastination quick-log screen
  /// (plan section 7.7, "User completes craving/procrastination form").
  Future<UrgeTimerSession> finish({required UrgeOutcome outcome}) async {
    final UrgeTimerSession current = state.session!;
    final CompleteUrgeTimerSessionUseCase completeUseCase =
        _ref.read(completeUrgeTimerSessionUseCaseProvider);

    final bool wasInterrupted = state.elapsedSeconds < state.totalSeconds;
    final UrgeTimerSession updated = current.copyWith(
      initialIntensity: state.initialIntensity,
      midIntensity: state.midIntensity,
      finalIntensity: state.finalIntensity,
    );
    final UrgeTimerSession saved = await completeUseCase(
      updated,
      wasCompleted: !wasInterrupted,
      wasInterrupted: wasInterrupted,
      completedDurationSeconds: state.elapsedSeconds,
      outcome: outcome,
      selectedType: state.selectedType,
    );

    state = state.copyWith(phase: UrgeTimerPhase.finished, session: saved, outcome: outcome);
    return saved;
  }

  /// Links the already-saved timer session to a craving event/cycle that
  /// the user just logged from the post-timer flow.
  Future<void> attachCravingLink({String? cycleId, String? eventId}) async {
    final UrgeTimerSession? current = state.session;
    if (current == null) {
      return;
    }
    final UrgeTimerRepository repository = _ref.read(urgeTimerRepositoryProvider);
    final UrgeTimerSession updated = current.copyWith(
      cravingCycleId: cycleId,
      cravingEventId: eventId,
      updatedAt: DateTime.now().toUtc(),
    );
    await repository.updateTimerSession(updated);
    state = state.copyWith(session: updated);
  }

  /// Links the already-saved timer session to a procrastination
  /// event/cycle that the user just logged from the post-timer flow.
  Future<void> attachProcrastinationLink({String? cycleId, String? eventId}) async {
    final UrgeTimerSession? current = state.session;
    if (current == null) {
      return;
    }
    final UrgeTimerRepository repository = _ref.read(urgeTimerRepositoryProvider);
    final UrgeTimerSession updated = current.copyWith(
      procrastinationCycleId: cycleId,
      procrastinationEventId: eventId,
      updatedAt: DateTime.now().toUtc(),
    );
    await repository.updateTimerSession(updated);
    state = state.copyWith(session: updated);
  }

  void reset() {
    _ticker?.cancel();
    state = const UrgeTimerState();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

final StateNotifierProvider<UrgeTimerController, UrgeTimerState> urgeTimerControllerProvider =
    StateNotifierProvider<UrgeTimerController, UrgeTimerState>(
  (Ref ref) => UrgeTimerController(ref),
);
