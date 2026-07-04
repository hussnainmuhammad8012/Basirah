/// A small bar chart comparing survived/failed/grey craving outcomes
/// (plan section 7.11, example insight: "You survived 70% of recorded
/// urges this month.").
library;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/database/daos/metrics_dao.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

class CravingOutcomeChart extends StatelessWidget {
  const CravingOutcomeChart({super.key, required this.counts});

  final CravingOutcomeCounts counts;

  @override
  Widget build(BuildContext context) {
    if (counts.total == 0) {
      return const Text('No cravings logged yet in this range.', style: AppTypography.subtitle);
    }

    final double maxY = <int>[counts.survived, counts.failed, counts.grey]
        .reduce((int a, int b) => a > b ? a : b)
        .toDouble();

    // fl_chart's BarChart has no built-in screen-reader semantics, so this
    // gives assistive tech one readable summary instead of silence (or
    // noisy, meaningless per-shape traversal).
    final String semanticLabel =
        'Craving outcomes chart: ${counts.survived} survived, ${counts.failed} failed, '
        '${counts.grey} unclear, out of ${counts.total} total.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          label: semanticLabel,
          child: ExcludeSemantics(
            child: SizedBox(
              height: 140,
              child: BarChart(
                BarChartData(
                  maxY: maxY <= 0 ? 1 : maxY * 1.2,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          final String label = switch (value.toInt()) {
                            0 => 'Survived',
                            1 => 'Failed',
                            _ => 'Grey',
                          };
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(label, style: AppTypography.label),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: <BarChartGroupData>[
                    _bar(0, counts.survived, AppColors.success),
                    _bar(1, counts.failed, AppColors.danger),
                    _bar(2, counts.grey, AppColors.warning),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${(counts.survivalRatio * 100).round()}% survived out of ${counts.total} recorded',
          style: AppTypography.subtitle,
        ),
      ],
    );
  }

  BarChartGroupData _bar(int x, int value, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: <BarChartRodData>[
        BarChartRodData(toY: value.toDouble(), color: color, width: 28, borderRadius: BorderRadius.circular(4)),
      ],
    );
  }
}
