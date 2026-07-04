/// A 24-hour bar chart of craving events by hour-of-day, for the
/// "Your most repeated craving this week happened in the evening" style
/// insight (plan section 7.11, "Example insights").
library;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/database/daos/metrics_dao.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

class TimeOfDayChart extends StatelessWidget {
  const TimeOfDayChart({super.key, required this.buckets});

  final List<HourBucketCount> buckets;

  @override
  Widget build(BuildContext context) {
    if (buckets.isEmpty) {
      return const Text('No cravings logged yet in this range.', style: AppTypography.subtitle);
    }

    final Map<int, int> byHour = <int, int>{for (final HourBucketCount b in buckets) b.hour: b.count};
    final int maxCount = buckets.map((HourBucketCount b) => b.count).reduce((int a, int b) => a > b ? a : b);
    final HourBucketCount peak = buckets.reduce(
      (HourBucketCount a, HourBucketCount b) => b.count > a.count ? b : a,
    );

    // fl_chart's BarChart has no built-in screen-reader semantics, so this
    // gives assistive tech one readable summary instead of silence.
    final String semanticLabel = maxCount == 0
        ? 'Time of day chart: no cravings logged yet in this range.'
        : 'Time of day chart: most common around ${_hourLabel(peak.hour)}, '
            'with ${peak.count} recorded then.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          label: semanticLabel,
          child: ExcludeSemantics(
            child: SizedBox(
              height: 120,
              child: BarChart(
                BarChartData(
                  maxY: maxCount * 1.2,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 6,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text('${value.toInt()}h', style: AppTypography.label),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List<BarChartGroupData>.generate(24, (int hour) {
                    final int count = byHour[hour] ?? 0;
                    return BarChartGroupData(
                      x: hour,
                      barRods: <BarChartRodData>[
                        BarChartRodData(toY: count.toDouble(), color: AppColors.primary, width: 6),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
        if (maxCount > 0) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Most common around ${_hourLabel(peak.hour)}.',
            style: AppTypography.subtitle,
          ),
        ],
      ],
    );
  }

  String _hourLabel(int hour) {
    final int displayHour = hour % 12 == 0 ? 12 : hour % 12;
    final String period = hour < 12 ? 'AM' : 'PM';
    return '$displayHour $period';
  }
}
