/// A placeholder screen for routes whose feature module has not been
/// implemented yet.
///
/// This keeps navigation fully wired (per plan Phase 1, "Add route
/// skeletons") while features are built out phase by phase. Each usage
/// should be replaced by the real feature screen when that phase is
/// implemented; see docs/local/ai_handoff_notes.md for current status.
library;

import 'package:flutter/material.dart';
import '../theme/app_spacing.dart';
import 'empty_state.dart';

class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title, this.icon = Icons.hourglass_top_outlined});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: EmptyState(
          icon: icon,
          title: '$title is coming soon',
          message: 'This module is planned in a later implementation phase.',
        ),
      ),
    );
  }
}
