/// Wraps [child] with a brief, subtle fade + slide-up entrance animation
/// (150-300ms per plan section 4.14, "Animations": short, calm, never
/// flashy), automatically skipped when the user enables "Reduced motion"
/// in Settings (plan section 9, "Add reduced motion setting").
///
/// Intentionally minimal: one shared widget instead of scattering
/// `.animate()` calls (and the reduced-motion check) across every screen
/// that wants an entrance effect.
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_settings_keys.dart';
import '../providers/core_providers.dart';

class EntranceFade extends ConsumerWidget {
  const EntranceFade({super.key, required this.child, this.delay = Duration.zero});

  final Widget child;

  /// Optional stagger delay, useful for animating list items in sequence.
  final Duration delay;

  static const Duration _duration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool reducedMotion =
        ref.watch(appSettingValueProvider(AppSettingsKeys.reducedMotionEnabled)).value == 'true';
    if (reducedMotion) {
      return child;
    }

    return child
        .animate(delay: delay)
        .fadeIn(duration: _duration, curve: Curves.easeOut)
        .slideY(begin: 0.08, end: 0, duration: _duration, curve: Curves.easeOut);
  }
}
