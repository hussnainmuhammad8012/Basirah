/// Procrastination cycle list screen (plan section 7.9).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/cycle_status_badge.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/entities/procrastination_cycle.dart';
import '../controllers/procrastination_logs_providers.dart';

class ProcrastinationCyclesScreen extends ConsumerWidget {
  const ProcrastinationCyclesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ProcrastinationCycle>> cyclesAsync = ref.watch(allProcrastinationCyclesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Procrastination cycles')),
      body: cyclesAsync.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
        data: (List<ProcrastinationCycle> cycles) {
          if (cycles.isEmpty) {
            return const EmptyState(
              icon: Icons.repeat_outlined,
              title: 'No procrastination cycles yet',
              message: 'Repeated avoidance around the same goal or requirement forms a cycle here.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: cycles.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) {
              final ProcrastinationCycle cycle = cycles[index];
              return BasirahCard(
                onTap: () => context.push(RouteNames.procrastinationCycleDetailPath(cycle.id)),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            cycle.title ?? 'Procrastination cycle',
                            style: AppTypography.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Started ${DateTimeUtils.formatDateTime(cycle.startedAt)}',
                            style: AppTypography.subtitle,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          CycleStatusBadge(status: cycle.status),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
