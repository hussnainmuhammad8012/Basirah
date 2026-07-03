/// Home screen (plan section 7.3).
///
/// The fastest entry point into the app's most important actions. The
/// 90-second timer button must always be reachable immediately after open.
/// Day planning, craving/procrastination quick-add, and the reminder panel
/// are placeholders until their phases are implemented (Phase 4 and 5).
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Basirah'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(RouteNames.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: <Widget>[
          _UrgeTimerButton(onTap: () => context.push(RouteNames.urgeTimer)),
          const SizedBox(height: AppSpacing.lg),
          const Text('Today', style: AppTypography.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          BasirahCard(
            onTap: () => context.push(RouteNames.dayStart),
            child: const Row(
              children: <Widget>[
                Icon(Icons.today_outlined, color: AppColors.primary),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text('No day started yet. Tap to start today\u2019s plan.'),
                ),
                Icon(Icons.chevron_right, color: AppColors.subtitle),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Quick access', style: AppTypography.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              _QuickAction(
                icon: Icons.flag_outlined,
                label: 'Goals',
                onTap: () => context.push(RouteNames.goals),
              ),
              _QuickAction(
                icon: Icons.bolt_outlined,
                label: 'Log craving',
                onTap: () => context.push(RouteNames.cravingLogs),
              ),
              _QuickAction(
                icon: Icons.hourglass_bottom_outlined,
                label: 'Log procrastination',
                onTap: () => context.push(RouteNames.procrastinationLogs),
              ),
              _QuickAction(
                icon: Icons.insights_outlined,
                label: 'Metrics',
                onTap: () => context.push(RouteNames.metrics),
              ),
              _QuickAction(
                icon: Icons.description_outlined,
                label: 'Reports',
                onTap: () => context.push(RouteNames.reports),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Gentle reminder', style: AppTypography.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          const BasirahCard(
            child: Text(
              'As you use Basirah, this space will show a brief note about '
              'yesterday\u2019s pattern and one thing to watch for today.',
              style: AppTypography.subtitle,
            ),
          ),
        ],
      ),
    );
  }
}

class _UrgeTimerButton extends StatelessWidget {
  const _UrgeTimerButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: AppColors.brandGradient),
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.self_improvement, color: Colors.white, size: 36),
            SizedBox(height: AppSpacing.sm),
            Text(
              'Start 90-second timer',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 4),
            Text(
              'Ride the wave. It always passes.',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      onTap: onTap,
      child: Container(
        width: 104,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Column(
          children: <Widget>[
            Icon(icon, color: AppColors.primary),
            const SizedBox(height: AppSpacing.xs),
            Text(label, textAlign: TextAlign.center, style: AppTypography.subtitle),
          ],
        ),
      ),
    );
  }
}
