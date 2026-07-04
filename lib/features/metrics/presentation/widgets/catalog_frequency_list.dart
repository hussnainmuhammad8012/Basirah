/// A short ranked list of catalog items with an event count, used for the
/// "most common" / "most failed" craving and procrastination sections
/// (plan section 7.11, "Dashboard sections").
library;

import 'package:flutter/material.dart';

import '../../../../core/database/daos/metrics_dao.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

class CatalogFrequencyList extends StatelessWidget {
  const CatalogFrequencyList({
    super.key,
    required this.items,
    required this.emptyMessage,
    this.countSuffix = 'times',
  });

  final List<CatalogFrequency> items;
  final String emptyMessage;
  final String countSuffix;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Text(emptyMessage, style: AppTypography.subtitle),
      );
    }

    return Column(
      children: items
          .map(
            (CatalogFrequency item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: <Widget>[
                  Expanded(child: Text(item.name, style: AppTypography.bodyMedium)),
                  Text(
                    '${item.count} $countSuffix',
                    style: AppTypography.subtitle.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}
