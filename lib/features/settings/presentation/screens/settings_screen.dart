/// Settings screen (plan section 7.14): six sections covering privacy &
/// security, timer, day planning, backups, appearance, and data.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/restart_widget.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_settings_keys.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/security/app_lock_service.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/confirmation_sheet.dart';
import '../../../day_planning/domain/entities/day_plan.dart';
import '../controllers/settings_providers.dart';
import '../widgets/settings_section.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: const <Widget>[
          _PrivacySecuritySection(),
          _TimerSection(),
          _DayPlanningSection(),
          _BackupsSection(),
          _AppearanceSection(),
          _DataSection(),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Privacy & security
// ---------------------------------------------------------------------

class _PrivacySecuritySection extends ConsumerWidget {
  const _PrivacySecuritySection();

  Future<void> _onToggleAppLock(BuildContext context, WidgetRef ref, bool value) async {
    final service = ref.read(appLockServiceProvider);
    if (value) {
      final bool hasPin = await service.hasPin();
      if (!context.mounted) {
        return;
      }
      if (!hasPin) {
        final bool? created = await context.push<bool>(RouteNames.pinSetup);
        if (created != true) {
          return;
        }
      }
      await service.setAppLockEnabled(true);
    } else {
      if (!context.mounted) {
        return;
      }
      final bool confirmed = await ConfirmationSheet.show(
        context,
        title: 'Turn off app lock?',
        message: 'Basirah will open without needing to unlock.',
        confirmLabel: 'Turn off',
        isDestructive: true,
      );
      if (!confirmed) {
        return;
      }
      await service.setAppLockEnabled(false);
    }
    ref.invalidate(lockSettingsProvider);
  }

  Future<void> _onToggleBiometric(WidgetRef ref, bool value) async {
    await ref.read(appLockServiceProvider).setBiometricUnlockEnabled(value);
    ref.invalidate(lockSettingsProvider);
  }

  Future<void> _pickAutoLockDuration(
    BuildContext context,
    WidgetRef ref,
    AutoLockDuration current,
  ) async {
    final AutoLockDuration? selected = await showModalBottomSheet<AutoLockDuration>(
      context: context,
      builder: (BuildContext context) => SafeArea(
        child: RadioGroup<AutoLockDuration>(
          groupValue: current,
          onChanged: (AutoLockDuration? value) => Navigator.of(context).pop(value),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Text('Auto-lock', style: AppTypography.titleMedium),
              ),
              for (final AutoLockDuration duration in AutoLockDuration.values)
                RadioListTile<AutoLockDuration>(
                  title: Text(duration.label),
                  value: duration,
                ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
    if (selected != null) {
      await ref.read(appLockServiceProvider).setAutoLockDuration(selected);
      ref.invalidate(lockSettingsProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<LockSettings> lockSettings = ref.watch(lockSettingsProvider);
    final AsyncValue<String?> hidePreview =
        ref.watch(appSettingValueProvider(AppSettingsKeys.hideAppPreviewEnabled));
    final AsyncValue<String?> exportWarning =
        ref.watch(appSettingValueProvider(AppSettingsKeys.exportWarningEnabled));

    return lockSettings.when(
      loading: () => const SettingsSection(title: 'Privacy & security', children: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ]),
      error: (Object error, StackTrace stackTrace) => const SettingsSection(
        title: 'Privacy & security',
        children: <Widget>[
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Text('Could not load these settings.'),
          ),
        ],
      ),
      data: (LockSettings settings) {
        return SettingsSection(
          title: 'Privacy & security',
          children: <Widget>[
            SettingsSwitchTile(
              title: 'App lock',
              subtitle: 'Require biometrics or a PIN to open Basirah.',
              value: settings.appLockEnabled,
              onChanged: (bool value) => _onToggleAppLock(context, ref, value),
            ),
            if (settings.appLockEnabled) ...<Widget>[
              if (settings.canCheckBiometrics)
                SettingsSwitchTile(
                  title: 'Biometric unlock',
                  subtitle: 'Use fingerprint or face unlock when available.',
                  value: settings.biometricEnabled,
                  onChanged: (bool value) => _onToggleBiometric(ref, value),
                ),
              SettingsNavTile(
                title: 'Change PIN',
                onTap: () => context.push(RouteNames.pinSetup),
              ),
              SettingsNavTile(
                title: 'Auto-lock',
                trailingText: settings.autoLockDuration.label,
                onTap: () => _pickAutoLockDuration(context, ref, settings.autoLockDuration),
              ),
            ],
            SettingsSwitchTile(
              title: 'Hide app preview',
              subtitle: 'Blur Basirah in the recent-apps switcher and block screenshots.',
              value: hidePreview.value == 'true',
              onChanged: (bool value) async {
                await ref.read(privacyScreenServiceProvider).setSecureScreenEnabled(value);
                await ref
                    .read(appSettingsDaoProvider)
                    .setValue(AppSettingsKeys.hideAppPreviewEnabled, value.toString());
              },
            ),
            SettingsSwitchTile(
              title: 'Warn before exporting',
              subtitle: 'Show a privacy reminder before sharing a report or backup.',
              value: exportWarning.value != 'false',
              onChanged: (bool value) async {
                await ref
                    .read(appSettingsDaoProvider)
                    .setValue(AppSettingsKeys.exportWarningEnabled, value.toString());
              },
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------
// Timer
// ---------------------------------------------------------------------

class _TimerSection extends ConsumerWidget {
  const _TimerSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<String?> haptics =
        ref.watch(appSettingValueProvider(AppSettingsKeys.hapticsEnabled));
    final AsyncValue<String?> intervalTicks =
        ref.watch(appSettingValueProvider(AppSettingsKeys.timerIntervalTicksEnabled));

    return SettingsSection(
      title: 'Timer',
      children: <Widget>[
        SettingsSwitchTile(
          title: 'Haptics',
          subtitle: 'Gentle vibration pulses during the 90-second timer.',
          value: haptics.value != 'false',
          onChanged: (bool value) async {
            await ref
                .read(appSettingsDaoProvider)
                .setValue(AppSettingsKeys.hapticsEnabled, value.toString());
          },
        ),
        SettingsSwitchTile(
          title: '15-second interval feedback',
          subtitle: 'Rotate grounding notes and pulse every 15 seconds.',
          value: intervalTicks.value != 'false',
          onChanged: (bool value) async {
            await ref
                .read(appSettingsDaoProvider)
                .setValue(AppSettingsKeys.timerIntervalTicksEnabled, value.toString());
          },
        ),
        SettingsNavTile(
          title: 'Grounding notes',
          subtitle: 'Manage the notes shown during the timer.',
          onTap: () => context.push(RouteNames.groundingNotes),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------
// Day planning
// ---------------------------------------------------------------------

class _DayPlanningSection extends ConsumerWidget {
  const _DayPlanningSection();

  Future<void> _pickEndOfDayTime(BuildContext context, WidgetRef ref, TimeOfDay current) async {
    final TimeOfDay? picked = await showTimePicker(context: context, initialTime: current);
    if (picked == null) {
      return;
    }
    final dao = ref.read(appSettingsDaoProvider);
    await dao.setValue(AppSettingsKeys.endOfDayHour, picked.hour.toString());
    await dao.setValue(AppSettingsKeys.endOfDayMinute, picked.minute.toString());
    final notificationService = ref.read(notificationServiceProvider);
    await notificationService.scheduleEndOfDayReminder(hour: picked.hour, minute: picked.minute);
  }

  Future<void> _pickDefaultDayType(BuildContext context, WidgetRef ref, DayType current) async {
    final DayType? selected = await showModalBottomSheet<DayType>(
      context: context,
      builder: (BuildContext context) => SafeArea(
        child: RadioGroup<DayType>(
          groupValue: current,
          onChanged: (DayType? value) => Navigator.of(context).pop(value),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Text('Default day type', style: AppTypography.titleMedium),
              ),
              for (final DayType type in DayType.values)
                RadioListTile<DayType>(
                  title: Text(_dayTypeLabel(type)),
                  value: type,
                ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
    if (selected != null) {
      await ref
          .read(appSettingsDaoProvider)
          .setValue(AppSettingsKeys.defaultDayType, selected.name);
    }
  }

  Future<void> _pickMinimumWorkMinutes(BuildContext context, WidgetRef ref, int current) async {
    final TextEditingController controller = TextEditingController(text: current.toString());
    final int? minutes = await showDialog<int>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Default minimum work minutes'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(suffixText: 'minutes'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(int.tryParse(controller.text)),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (minutes != null && minutes > 0) {
      await ref
          .read(appSettingsDaoProvider)
          .setValue(AppSettingsKeys.defaultMinimumWorkMinutes, minutes.toString());
    }
  }

  String _dayTypeLabel(DayType type) => switch (type) {
        DayType.singleGoal => 'Single goal day',
        DayType.multiGoal => 'Multi goal day',
        DayType.singleRequirement => 'Single requirement day',
        DayType.multiRequirement => 'Multi requirement day',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<String?> hourValue =
        ref.watch(appSettingValueProvider(AppSettingsKeys.endOfDayHour));
    final AsyncValue<String?> minuteValue =
        ref.watch(appSettingValueProvider(AppSettingsKeys.endOfDayMinute));
    final AsyncValue<String?> dayTypeValue =
        ref.watch(appSettingValueProvider(AppSettingsKeys.defaultDayType));
    final AsyncValue<String?> minWorkValue =
        ref.watch(appSettingValueProvider(AppSettingsKeys.defaultMinimumWorkMinutes));

    final TimeOfDay endOfDay = TimeOfDay(
      hour: int.tryParse(hourValue.value ?? '') ?? 21,
      minute: int.tryParse(minuteValue.value ?? '') ?? 0,
    );
    final DayType defaultDayType = DayType.values.firstWhere(
      (DayType type) => type.name == dayTypeValue.value,
      orElse: () => DayType.singleGoal,
    );
    final int minWorkMinutes = int.tryParse(minWorkValue.value ?? '') ?? 60;

    return SettingsSection(
      title: 'Day planning',
      children: <Widget>[
        SettingsNavTile(
          title: 'End-of-day time',
          trailingText: endOfDay.format(context),
          onTap: () => _pickEndOfDayTime(context, ref, endOfDay),
        ),
        SettingsNavTile(
          title: 'Default day type',
          trailingText: _dayTypeLabel(defaultDayType),
          onTap: () => _pickDefaultDayType(context, ref, defaultDayType),
        ),
        SettingsNavTile(
          title: 'Default minimum work time',
          trailingText: '$minWorkMinutes min',
          onTap: () => _pickMinimumWorkMinutes(context, ref, minWorkMinutes),
        ),
        SettingsNavTile(
          title: 'Day-to-day tasks templates',
          onTap: () => context.push(RouteNames.dayToDayTasks),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------
// Backups
// ---------------------------------------------------------------------

class _BackupsSection extends ConsumerWidget {
  const _BackupsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<String?> lastBackupValue =
        ref.watch(appSettingValueProvider(AppSettingsKeys.lastBackupAt));
    final DateTime? lastBackupAt =
        lastBackupValue.value == null ? null : DateTime.tryParse(lastBackupValue.value!);

    return SettingsSection(
      title: 'Backups',
      children: <Widget>[
        SettingsNavTile(
          title: 'Backup & Restore',
          subtitle: lastBackupAt == null
              ? 'No backup yet.'
              : 'Last backup: ${DateFormat('MMM d, yyyy \u2022 h:mm a').format(lastBackupAt.toLocal())}',
          onTap: () => context.push(RouteNames.backup),
        ),
        const SettingsNavTile(
          title: 'Google Drive backup',
          trailingText: 'Coming soon',
          onTap: null,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------
// Appearance
// ---------------------------------------------------------------------

class _AppearanceSection extends ConsumerWidget {
  const _AppearanceSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<String?> reducedMotion =
        ref.watch(appSettingValueProvider(AppSettingsKeys.reducedMotionEnabled));

    return SettingsSection(
      title: 'Appearance',
      children: <Widget>[
        SettingsSwitchTile(
          title: 'Reduced motion',
          subtitle: 'Use simpler, shorter transitions.',
          value: reducedMotion.value == 'true',
          onChanged: (bool value) async {
            await ref
                .read(appSettingsDaoProvider)
                .setValue(AppSettingsKeys.reducedMotionEnabled, value.toString());
          },
        ),
        const SettingsNavTile(
          title: 'Dark theme',
          trailingText: 'Coming soon',
          onTap: null,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------
// Data
// ---------------------------------------------------------------------

class _DataSection extends ConsumerWidget {
  const _DataSection();

  Future<void> _checkIntegrity(BuildContext context, WidgetRef ref) async {
    final bool ok =
        await ref.read(dataManagementServiceProvider).checkIntegrity(ref.read(appDatabaseProvider));
    if (!context.mounted) {
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Database health check'),
        content: Text(ok
            ? 'Everything looks healthy.'
            : 'An issue was found. Consider restoring from a recent backup.'),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK')),
        ],
      ),
    );
  }

  Future<void> _deleteAllData(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await ConfirmationSheet.show(
      context,
      title: 'Delete all data?',
      message: 'This permanently deletes every goal, requirement, log, and setting stored in '
          'Basirah. This cannot be undone. Consider creating a backup first.',
      confirmLabel: 'Delete everything',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    await ref.read(dataManagementServiceProvider).deleteAllData(ref.read(appDatabaseProvider));
    if (context.mounted) {
      RestartWidget.restartApp(context);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsSection(
      title: 'Data',
      children: <Widget>[
        SettingsNavTile(
          title: 'Export all data',
          subtitle: 'Create a full encrypted backup you can save anywhere.',
          onTap: () => context.push(RouteNames.backup),
        ),
        SettingsNavTile(
          title: 'Database health check',
          onTap: () => _checkIntegrity(context, ref),
        ),
        SettingsNavTile(
          title: 'Delete all data',
          destructive: true,
          onTap: () => _deleteAllData(context, ref),
        ),
      ],
    );
  }
}
