/// Craving cycle list screen (plan section 7.8, "Craving screens": "Craving
/// cycle list").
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
import '../../domain/entities/craving_cycle.dart';
import '../controllers/craving_logs_providers.dart';

class CravingCyclesScreen extends ConsumerWidget {
  const CravingCyclesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<CravingCycle>> cyclesAsync = ref.watch(allCravingCyclesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Craving cycles')),
      body: cyclesAsync.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => Center(child: Text('Error: $error')),
        data: (List<CravingCycle> cycles) {
          if (cycles.isEmpty) {
            return const EmptyState(
              icon: Icons.repeat_outlined,
              title: 'No craving cycles yet',
              message: 'When the same craving repeats within a short window, it forms a cycle here.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: cycles.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) {
              final CravingCycle cycle = cycles[index];
              return BasirahCard(
                onTap: () => context.push(RouteNames.cravingCycleDetailPath(cycle.id)),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            cycle.title ?? 'Craving cycle',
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
