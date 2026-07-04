/// Small shared building blocks for the Settings screen's sectioned
/// layout (plan section 7.14 lists six sections).
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_card.dart';

class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm, left: AppSpacing.xs),
            child: Text(title.toUpperCase(), style: AppTypography.label),
          ),
          BasirahCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(
              children: <Widget>[
                for (int i = 0; i < children.length; i++) ...<Widget>[
                  if (i > 0) const Divider(height: 1),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsSwitchTile extends StatelessWidget {
  const SettingsSwitchTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: AppTypography.bodyLarge),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: AppTypography.bodyMedium.copyWith(color: AppColors.subtitle)),
      value: value,
      onChanged: onChanged,
    );
  }
}

class SettingsNavTile extends StatelessWidget {
  const SettingsNavTile({
    super.key,
    required this.title,
    this.subtitle,
    this.trailingText,
    this.destructive = false,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? trailingText;
  final bool destructive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: AppTypography.bodyLarge.copyWith(color: destructive ? AppColors.danger : null),
      ),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: AppTypography.bodyMedium.copyWith(color: AppColors.subtitle)),
      trailing: trailingText != null
          ? Text(trailingText!, style: AppTypography.bodyMedium.copyWith(color: AppColors.subtitle))
          : const Icon(Icons.chevron_right, color: AppColors.subtitle),
      onTap: onTap,
    );
  }
}
