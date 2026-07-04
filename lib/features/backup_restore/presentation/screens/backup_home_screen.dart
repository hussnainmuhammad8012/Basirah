/// Backup & Restore screen (plan section 7.13).
///
/// Single screen covering: last-backup summary, create-backup flow
/// (passphrase prompt -> build package -> share sheet), restore flow
/// (pick file -> preview -> passphrase prompt -> confirm -> restore ->
/// app restart), a local backup-reminder schedule toggle, and recent
/// backup history. Google Drive upload is intentionally out of scope for
/// now (plan section 17 lists it as a non-MVP "later" enhancement); the
/// destination is always local, user-controlled (via the OS share sheet),
/// matching how report exports already work.
library;

import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/restart_widget.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_settings_keys.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_button.dart';
import '../../../../core/widgets/basirah_card.dart';
import '../../../../core/widgets/confirmation_sheet.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../data/services/backup_service.dart';
import '../../domain/entities/backup_record.dart';
import '../controllers/backup_providers.dart';
import '../widgets/backup_history_tile.dart';

class BackupHomeScreen extends ConsumerStatefulWidget {
  const BackupHomeScreen({super.key});

  @override
  ConsumerState<BackupHomeScreen> createState() => _BackupHomeScreenState();
}

class _BackupHomeScreenState extends ConsumerState<BackupHomeScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<BackupRecord>> history = ref.watch(recentBackupsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Backup & Restore')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            const _IntroCard(),
            const SizedBox(height: AppSpacing.lg),
            BasirahCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Text('Create a backup', style: AppTypography.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Bundles all of your Basirah data into one encrypted file, protected '
                    'with a passphrase you choose. Only you can open it.',
                    style: AppTypography.bodyMedium.copyWith(color: AppColors.subtitle),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  BasirahPrimaryButton(
                    label: _busy ? 'Working\u2026' : 'Create backup',
                    icon: Icons.lock_outline,
                    isLoading: _busy,
                    onPressed: _busy ? null : _createBackup,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            BasirahCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Text('Restore from a backup', style: AppTypography.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Replaces everything currently in Basirah with the contents of a '
                    'backup file. A safety copy of your current data is kept first.',
                    style: AppTypography.bodyMedium.copyWith(color: AppColors.subtitle),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  BasirahSecondaryButton(
                    label: 'Choose backup file\u2026',
                    icon: Icons.folder_open_outlined,
                    onPressed: _busy ? null : _restoreBackup,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const _ScheduleCard(),
            const SizedBox(height: AppSpacing.lg),
            const Text('Recent backups', style: AppTypography.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            history.when(
              data: (List<BackupRecord> records) {
                if (records.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: EmptyState(
                      icon: Icons.history_outlined,
                      title: 'No backups yet',
                      message: 'Your backup history will show up here.',
                    ),
                  );
                }
                return BasirahCard(
                  child: Column(
                    children: <Widget>[
                      for (int i = 0; i < records.length; i++) ...<Widget>[
                        if (i > 0) const Divider(height: AppSpacing.md),
                        BackupHistoryTile(record: records[i]),
                      ],
                    ],
                  ),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              error: (Object error, StackTrace stackTrace) =>
                  const Text('Could not load backup history.', style: AppTypography.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createBackup() async {
    final String? passphrase = await _promptPassphrase(context, isNewPassphrase: true);
    if (passphrase == null || !mounted) {
      return;
    }

    setState(() => _busy = true);
    final BackupService service = ref.read(backupServiceProvider);
    final DateTime now = DateTime.now();
    final String fileName = service.backupFileName(now);

    try {
      final Uint8List package = await service.createBackupPackage(passphrase: passphrase);
      await service.sharePackage(package, fileName: fileName);

      await ref.read(backupRepositoryProvider).recordBackup(
            BackupRecord(
              id: now.microsecondsSinceEpoch.toString(),
              backupType: BackupType.manualLocal,
              destination: BackupDestination.local,
              fileName: fileName,
              createdAt: now,
              status: BackupStatus.success,
            ),
          );
      await ref.read(appSettingsDaoProvider).setValue(
            AppSettingsKeys.lastBackupAt,
            now.toUtc().toIso8601String(),
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup created.')),
        );
      }
    } on BackupOperationException catch (error) {
      await ref.read(backupRepositoryProvider).recordBackup(
            BackupRecord(
              id: '${now.microsecondsSinceEpoch}-failed',
              backupType: BackupType.manualLocal,
              destination: BackupDestination.local,
              fileName: fileName,
              createdAt: now,
              status: BackupStatus.failed,
              errorMessage: error.message,
            ),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _restoreBackup() async {
    final FilePickerResult? picked = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: <String>[AppConstants.backupFileExtension],
    );
    final Uint8List? bytes = picked?.files.singleOrNull?.bytes;
    if (bytes == null || !mounted) {
      return;
    }

    final BackupService service = ref.read(backupServiceProvider);
    final BackupPreview preview;
    try {
      preview = service.previewPackage(bytes);
    } on BackupOperationException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
      }
      return;
    }

    if (!mounted) {
      return;
    }
    final String createdLabel = preview.createdAt == null
        ? 'an unknown date'
        : DateFormat('MMM d, yyyy \u2022 h:mm a').format(preview.createdAt!.toLocal());

    final bool confirmed = await ConfirmationSheet.show(
      context,
      title: 'Restore this backup?',
      message: 'This backup was created on $createdLabel. Restoring will replace everything '
          'currently in Basirah. A safety copy of your current data will be kept, but the '
          'app will need to restart afterwards.',
      confirmLabel: 'Continue',
      isDestructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }

    final String? passphrase = await _promptPassphrase(context, isNewPassphrase: false);
    if (passphrase == null || !mounted) {
      return;
    }

    setState(() => _busy = true);
    try {
      await service.restoreFromPackage(package: bytes, passphrase: passphrase);
      if (!mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) => AlertDialog(
          title: const Text('Restore complete'),
          content: const Text('Basirah needs to restart to finish loading your restored data.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Restart now'),
            ),
          ],
        ),
      );
      if (mounted) {
        RestartWidget.restartApp(context);
      }
    } on BackupOperationException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<String?> _promptPassphrase(BuildContext context, {required bool isNewPassphrase}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) => _PassphraseSheet(isNewPassphrase: isNewPassphrase),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard();

  @override
  Widget build(BuildContext context) {
    return BasirahCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.shield_outlined, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Backups are encrypted on this device before they ever leave it. Basirah never '
              'uploads anything automatically \u2014 you choose where each backup is saved.',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.subtitle),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleCard extends ConsumerWidget {
  const _ScheduleCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<String?> enabledValue =
        ref.watch(appSettingValueProvider(AppSettingsKeys.backupReminderEnabled));
    final bool enabled = enabledValue.value == 'true';

    final AsyncValue<String?> frequencyValue =
        ref.watch(appSettingValueProvider(AppSettingsKeys.backupScheduleFrequencyDays));
    final int frequencyDays = int.tryParse(frequencyValue.value ?? '') ?? 7;

    return BasirahCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Backup reminders'),
            subtitle: Text('A gentle nudge every $frequencyDays days if you haven\u2019t backed up.'),
            value: enabled,
            onChanged: (bool value) async {
              await ref
                  .read(appSettingsDaoProvider)
                  .setValue(AppSettingsKeys.backupReminderEnabled, value.toString());
            },
          ),
          if (enabled) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: <int>[3, 7, 14, 30].map((int days) {
                return ChoiceChip(
                  label: Text('$days days'),
                  selected: frequencyDays == days,
                  onSelected: (bool selected) async {
                    if (!selected) {
                      return;
                    }
                    await ref.read(appSettingsDaoProvider).setValue(
                          AppSettingsKeys.backupScheduleFrequencyDays,
                          days.toString(),
                        );
                  },
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}



class _PassphraseSheet extends StatefulWidget {
  const _PassphraseSheet({required this.isNewPassphrase});

  final bool isNewPassphrase;

  @override
  State<_PassphraseSheet> createState() => _PassphraseSheetState();
}

class _PassphraseSheetState extends State<_PassphraseSheet> {
  final TextEditingController _passphraseController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _passphraseController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _error = null);
    if (_passphraseController.text.trim().isEmpty) {
      setState(() => _error = 'Enter a passphrase.');
      return;
    }
    if (widget.isNewPassphrase && _passphraseController.text != _confirmController.text) {
      setState(() => _error = 'Passphrases do not match.');
      return;
    }
    Navigator.of(context).pop(_passphraseController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              widget.isNewPassphrase ? 'Choose a backup passphrase' : 'Enter the backup passphrase',
              style: AppTypography.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              widget.isNewPassphrase
                  ? 'You will need this passphrase to restore this backup later. Basirah does '
                      'not store it \u2014 if you lose it, this backup cannot be recovered.'
                  : 'This is the passphrase you chose when this backup was created.',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.subtitle),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _passphraseController,
              obscureText: _obscure,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Passphrase',
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  tooltip: _obscure ? 'Show passphrase' : 'Hide passphrase',
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            if (widget.isNewPassphrase) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _confirmController,
                obscureText: _obscure,
                decoration: const InputDecoration(labelText: 'Confirm passphrase'),
                onSubmitted: (_) => _submit(),
              ),
            ],
            if (_error != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(_error!, style: AppTypography.bodyMedium.copyWith(color: AppColors.danger)),
            ],
            const SizedBox(height: AppSpacing.lg),
            BasirahPrimaryButton(label: 'Continue', onPressed: _submit),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
