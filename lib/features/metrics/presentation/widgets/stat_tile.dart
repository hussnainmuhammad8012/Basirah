/// A small "number + label" tile used to pack several stats into a single
/// dashboard card (plan section 7.11, "Dashboard sections").
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.value, required this.label, this.valueColor});

  final String value;
  final String label;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          style: AppTypography.headlineMedium.copyWith(color: valueColor ?? AppColors.text, fontSize: 20),
        ),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.subtitle),
      ],
    );
  }
}

/// Lays out a row of [StatTile]s with even spacing, wrapping onto a new
/// line on narrow screens.
class StatTileRow extends StatelessWidget {
  const StatTileRow({super.key, required this.tiles});

  final List<StatTile> tiles;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.md,
      children: tiles,
    );
  }
}
