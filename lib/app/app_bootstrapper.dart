/// Performs the app's one-shot async startup work and then builds the
/// real widget tree (plan section 7.1 responsibilities, formerly done
/// directly in `main()`).
///
/// Pulled out of `main.dart` into its own widget so it can be re-run from
/// scratch via [RestartWidget] after a backup restore replaces the
/// on-disk database file — `main()` itself only runs once per process,
/// but this widget can be rebuilt with a fresh [Key].
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_settings_keys.dart';
import '../core/database/app_database.dart';
import '../core/database/database_connection.dart';
import '../core/notifications/notification_service.dart';
import '../core/providers/core_providers.dart';
import '../core/security/app_lock_service.dart';
import '../core/security/encryption_key_service.dart';
import '../core/security/privacy_screen_service.dart';
import '../core/security/secure_storage_service.dart';
import '../core/theme/app_colors.dart';
import 'basirah_app.dart';
import 'router/app_router.dart';
import 'router/route_names.dart';

class AppBootstrapper extends StatefulWidget {
  const AppBootstrapper({super.key});

  @override
  State<AppBootstrapper> createState() => _AppBootstrapperState();
}

class _BootstrapResult {
  const _BootstrapResult({required this.database, required this.initialLocation});

  final AppDatabase database;
  final String initialLocation;
}

class _AppBootstrapperState extends State<AppBootstrapper> {
  late final Future<_BootstrapResult> _future = _bootstrap();

  Future<_BootstrapResult> _bootstrap() async {
    final SecureStorageService secureStorage = SecureStorageService();
    final EncryptionKeyService encryptionKeyService = EncryptionKeyService(secureStorage);
    final String databaseKey = await encryptionKeyService.getOrCreateDatabaseKey();

    final AppDatabase database = AppDatabase(openEncryptedConnection(databaseKey));

    final String? onboardingCompleted =
        await database.appSettingsDao.getValue(AppSettingsKeys.onboardingCompleted);

    String initialLocation;
    if (onboardingCompleted != 'true') {
      initialLocation = RouteNames.onboarding;
    } else {
      final AppLockService appLockService = AppLockService(secureStorage);
      final bool lockEnabled = await appLockService.isAppLockEnabled();
      initialLocation = lockEnabled ? RouteNames.lock : RouteNames.home;

      await _rearmEndOfDayReminder(database);
      await _rearmBackupReminder(database);
      await _applyPrivacyScreenPreference(database);
    }

    return _BootstrapResult(database: database, initialLocation: initialLocation);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_BootstrapResult>(
      future: _future,
      builder: (BuildContext context, AsyncSnapshot<_BootstrapResult> snapshot) {
        if (!snapshot.hasData) {
          return const _StartupSplash();
        }
        final _BootstrapResult result = snapshot.data!;
        return ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(result.database),
          ],
          child: BasirahApp(router: buildAppRouter(initialLocation: result.initialLocation)),
        );
      },
    );
  }
}

class _StartupSplash extends StatelessWidget {
  const _StartupSplash();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ),
    );
  }
}

Future<void> _applyPrivacyScreenPreference(AppDatabase database) async {
  try {
    final String? enabled =
        await database.appSettingsDao.getValue(AppSettingsKeys.hideAppPreviewEnabled);
    await const PrivacyScreenService().setSecureScreenEnabled(enabled == 'true');
  } catch (_) {
    // Best-effort; never block app startup.
  }
}

Future<void> _rearmEndOfDayReminder(AppDatabase database) async {
  try {
    final String? hourText =
        await database.appSettingsDao.getValue(AppSettingsKeys.endOfDayHour);
    final String? minuteText =
        await database.appSettingsDao.getValue(AppSettingsKeys.endOfDayMinute);
    final int? hour = hourText == null ? null : int.tryParse(hourText);
    final int? minute = minuteText == null ? null : int.tryParse(minuteText);
    if (hour == null || minute == null) {
      return;
    }
    await NotificationService().scheduleEndOfDayReminder(hour: hour, minute: minute);
  } catch (_) {
    // Notifications are a convenience feature; never block app startup.
  }
}

/// Reschedules the "time for a backup" reminder (plan section 7.13,
/// "Implement scheduled backup reminder") based on the most recent
/// successful backup and the user's chosen frequency. Local
/// notifications do not persist across every device/OS event (e.g. a
/// reboot can clear them), so this is re-armed on every startup, mirroring
/// the end-of-day reminder above.
Future<void> _rearmBackupReminder(AppDatabase database) async {
  try {
    final String? enabledText =
        await database.appSettingsDao.getValue(AppSettingsKeys.backupReminderEnabled);
    if (enabledText != 'true') {
      await NotificationService().cancelBackupReminder();
      return;
    }
    final String? frequencyText =
        await database.appSettingsDao.getValue(AppSettingsKeys.backupScheduleFrequencyDays);
    final int frequencyDays = int.tryParse(frequencyText ?? '') ?? 7;

    final BackupHistoryRow? lastBackup = await database.backupHistoryDao.getMostRecentSuccessfulBackup();
    final DateTime base = lastBackup?.createdAt ?? DateTime.now().toUtc();
    final DateTime nextReminder = base.add(Duration(days: frequencyDays));

    await NotificationService().scheduleBackupReminder(
      at: nextReminder.isBefore(DateTime.now())
          ? DateTime.now().add(const Duration(minutes: 1))
          : nextReminder,
    );
  } catch (_) {
    // Notifications are a convenience feature; never block app startup.
  }
}
