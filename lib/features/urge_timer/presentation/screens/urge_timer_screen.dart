/// The 90-second urge timer screen (plan section 7.7, "Timer flow").
///
/// Starts counting down the instant the screen opens. The low-friction
/// "Craving or Procrastination?" prompt appears once, after the first
/// interval, as an inline banner that never pauses the countdown. Detailed
/// capture only happens after the countdown ends or the user stops early.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/domain/urge_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../domain/entities/urge_timer_session.dart';
import '../controllers/urge_timer_controller.dart';
import '../widgets/timer_progress_ring.dart';

class UrgeTimerScreen extends ConsumerStatefulWidget {
  const UrgeTimerScreen({super.key});

  @override
  ConsumerState<UrgeTimerScreen> createState() => _UrgeTimerScreenState();
}

class _UrgeTimerScreenState extends ConsumerState<UrgeTimerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(urgeTimerControllerProvider.notifier).start();
    });
  }

  @override
  void dispose() {
    // Best-effort: stop any running countdown when leaving this screen.
    // Guarded because, during abrupt teardown (e.g. app/test shutdown),
    // the provider container may already be gone.
    try {
      ref.read(urgeTimerControllerProvider.notifier).reset();
    } catch (_) {
      // Ignore: nothing meaningful to clean up if the container is gone.
    }
    super.dispose();
  }

  Future<void> _finishAndRoute(UrgeOutcome outcome) async {
    final UrgeTimerController controller = ref.read(urgeTimerControllerProvider.notifier);
    final UrgeTimerState stateBefore = ref.read(urgeTimerControllerProvider);
    final TimerSelectedType? selectedType = stateBefore.selectedType;
    final int? intensity =
        stateBefore.finalIntensity ?? stateBefore.midIntensity ?? stateBefore.initialIntensity;

    final UrgeTimerSession saved = await controller.finish(outcome: outcome);
    if (!mounted) {
      return;
    }

    if (selectedType == TimerSelectedType.craving) {
      context.pushReplacement(
        RouteNames.logCravingEventPath(
          timerSessionId: saved.id,
          intensity: intensity,
          outcome: _outcomeToRawValue(outcome),
        ),
      );
    } else if (selectedType == TimerSelectedType.procrastination) {
      context.pushReplacement(
        RouteNames.logProcrastinationEventPath(timerSessionId: saved.id),
      );
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(RouteNames.home);
    }
  }

  String _outcomeToRawValue(UrgeOutcome outcome) {
    switch (outcome) {
      case UrgeOutcome.survived:
        return 'survived';
      case UrgeOutcome.failed:
        return 'failed';
      case UrgeOutcome.grey:
        return 'grey';
      case UrgeOutcome.unknown:
        return 'unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    final UrgeTimerState state = ref.watch(urgeTimerControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('90-second timer'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.format_quote_outlined),
            tooltip: 'Manage grounding notes',
            onPressed: () => context.push(RouteNames.groundingNotes),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: switch (state.phase) {
            UrgeTimerPhase.idle => const _StartingView(),
            UrgeTimerPhase.running => _RunningView(state: state, onCancel: () {
                ref.read(urgeTimerControllerProvider.notifier).cancelEarly();
              }),
            UrgeTimerPhase.awaitingOutcome =>
              _OutcomeView(state: state, onOutcomeChosen: _finishAndRoute),
            UrgeTimerPhase.finished => const _FinishedView(),
          },
        ),
      ),
    );
  }
}

class _StartingView extends StatelessWidget {
  const _StartingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          CircularProgressIndicator(),
          SizedBox(height: AppSpacing.md),
          Text('Starting...', style: AppTypography.subtitle),
        ],
      ),
    );
  }
}

class _RunningView extends ConsumerWidget {
  const _RunningView({required this.state, required this.onCancel});

  final UrgeTimerState state;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                const SizedBox(height: AppSpacing.lg),
                TimerProgressRing(
                  remainingSeconds: state.remainingSeconds,
                  totalSeconds: state.totalSeconds,
                ),
                const SizedBox(height: AppSpacing.xl),
                if (state.currentNote != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: Text(
                      state.currentNote!.body,
                      textAlign: TextAlign.center,
                      style: AppTypography.titleMedium,
                    ),
                  ),
                const SizedBox(height: AppSpacing.xl),
                _IntensityQuickPicker(
                  onTap: (int value) =>
                      ref.read(urgeTimerControllerProvider.notifier).recordIntensity(
                            initial: state.initialIntensity == null ? value : null,
                            mid: state.initialIntensity != null && state.midIntensity == null
                                ? value
                                : null,
                            finalValue: state.initialIntensity != null && state.midIntensity != null
                                ? value
                                : null,
                          ),
                ),
              ],
            ),
          ),
        ),
        if (state.showTypePrompt) ...<Widget>[
          _TypePromptBanner(
            onSelect: (TimerSelectedType type) =>
                ref.read(urgeTimerControllerProvider.notifier).selectType(type),
            onDismiss: () => ref.read(urgeTimerControllerProvider.notifier).dismissTypePrompt(),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        BasirahSecondaryButton(label: "I'm okay now / stop", onPressed: onCancel),
      ],
    );
  }
}

class _IntensityQuickPicker extends StatelessWidget {
  const _IntensityQuickPicker({required this.onTap});

  final void Function(int value) onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const Text('How intense is it right now? (optional)', style: AppTypography.label),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.xs,
          children: List<Widget>.generate(10, (int i) {
            final int value = i + 1;
            return ActionChip(
              label: Text('$value'),
              onPressed: () => onTap(value),
            );
          }),
        ),
      ],
    );
  }
}

class _TypePromptBanner extends StatelessWidget {
  const _TypePromptBanner({required this.onSelect, required this.onDismiss});

  final void Function(TimerSelectedType type) onSelect;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        children: <Widget>[
          const Text('Is this a craving or procrastination?', style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onSelect(TimerSelectedType.craving),
                  child: const Text('Craving'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onSelect(TimerSelectedType.procrastination),
                  child: const Text('Procrastination'),
                ),
              ),
            ],
          ),
          TextButton(onPressed: onDismiss, child: const Text('Skip for now')),
        ],
      ),
    );
  }
}

class _OutcomeView extends StatelessWidget {
  const _OutcomeView({required this.state, required this.onOutcomeChosen});

  final UrgeTimerState state;
  final Future<void> Function(UrgeOutcome outcome) onOutcomeChosen;

  @override
  Widget build(BuildContext context) {
    final bool completed = state.elapsedSeconds >= state.totalSeconds;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(
          completed ? Icons.check_circle_outline : Icons.pause_circle_outline,
          size: 56,
          color: completed ? AppColors.success : AppColors.subtitle,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          completed ? 'You made it through 90 seconds.' : 'Timer stopped early.',
          textAlign: TextAlign.center,
          style: AppTypography.titleLarge,
        ),
        const SizedBox(height: AppSpacing.lg),
        const Text('What happened?', style: AppTypography.subtitle),
        const SizedBox(height: AppSpacing.md),
        BasirahPrimaryButton(
          label: 'Survived the urge',
          onPressed: () => onOutcomeChosen(UrgeOutcome.survived),
        ),
        const SizedBox(height: AppSpacing.sm),
        BasirahSecondaryButton(
          label: 'Grey / partial',
          onPressed: () => onOutcomeChosen(UrgeOutcome.grey),
        ),
        const SizedBox(height: AppSpacing.sm),
        BasirahSecondaryButton(
          label: 'Gave in / failed',
          onPressed: () => onOutcomeChosen(UrgeOutcome.failed),
        ),
      ],
    );
  }
}

class _FinishedView extends StatelessWidget {
  const _FinishedView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Saved. Well done for showing up for yourself.', textAlign: TextAlign.center),
    );
  }
}
