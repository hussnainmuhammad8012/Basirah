/// Circular countdown indicator for the 90-second urge timer.
///
/// The ring animates smoothly between each one-second tick (plan section
/// 4.14: "Timer animation should be smooth and focused") rather than
/// jumping in discrete steps, via [TweenAnimationBuilder]. On the very
/// first frame `begin == end`, so it starts full instantly with no
/// animation; every tick after that, `begin` is implicitly the ring's
/// current value (handled by `TweenAnimationBuilder`/
/// `ImplicitlyAnimatedWidget` itself) and it glides to the new value.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/duration_utils.dart';

class TimerProgressRing extends StatelessWidget {
  const TimerProgressRing({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
  });

  final int remainingSeconds;
  final int totalSeconds;

  @override
  Widget build(BuildContext context) {
    final double progress = totalSeconds == 0 ? 0 : remainingSeconds / totalSeconds;
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          SizedBox(
            width: 220,
            height: 220,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: progress, end: progress),
              duration: const Duration(milliseconds: 950),
              curve: Curves.linear,
              builder: (BuildContext context, double value, Widget? child) {
                return CircularProgressIndicator(
                  value: value.clamp(0, 1),
                  strokeWidth: 12,
                  backgroundColor: AppColors.border,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                );
              },
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                DurationUtils.formatSeconds(remainingSeconds),
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 4),
              const Text('remaining', style: TextStyle(color: AppColors.subtitle)),
            ],
          ),
        ],
      ),
    );
  }
}
