/// A single row in the "Recent backups" history list.
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/backup_record.dart';

class BackupHistoryTile extends StatelessWidget {
  const BackupHistoryTile({super.key, required this.record});

  final BackupRecord record;

  @override
  Widget build(BuildContext context) {
    final bool failed = record.status == BackupStatus.failed;
    final IconData icon = switch (record.status) {
      BackupStatus.success => Icons.check_circle_outline,
      BackupStatus.failed => Icons.error_outline,
      BackupStatus.inProgress => Icons.hourglass_top_outlined,
    };
    final Color color = failed ? AppColors.danger : AppColors.success;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: color, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(record.fileName, style: AppTypography.bodyMedium),
                const SizedBox(height: 2),
                Text(
                  DateFormat('MMM d, yyyy \u2022 h:mm a').format(record.createdAt.toLocal()),
                  style: AppTypography.bodyMedium.copyWith(color: AppColors.subtitle),
                ),
                if (failed && record.errorMessage != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    record.errorMessage!,
                    style: AppTypography.bodyMedium.copyWith(color: AppColors.danger),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
