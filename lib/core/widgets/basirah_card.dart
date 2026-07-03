/// A reusable soft-bordered card container matching the plan's layout
/// style: cards with soft borders, generous padding, no clutter
/// (section 11.2).
library;

import 'package:flutter/material.dart';
import '../theme/app_spacing.dart';

class BasirahCard extends StatelessWidget {
  const BasirahCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget card = Card(
      child: Padding(
        padding: padding,
        child: child,
      ),
    );

    if (onTap == null) {
      return card;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      onTap: onTap,
      child: card,
    );
  }
}
