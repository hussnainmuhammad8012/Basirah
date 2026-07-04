/// App entry point.
///
/// Responsibilities (plan section 7.1):
/// - Initialize Flutter binding.
/// - Open the encrypted local database (generating its key on first
///   launch).
/// - Decide the first route: onboarding on first launch, lock screen if
///   app lock is enabled, home otherwise.
/// - Provide the Riverpod root scope with the database overridden.
/// - Re-arm the end-of-day reminder notification (best-effort; a device
///   reboot or app reinstall can clear scheduled notifications).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/basirah_app.dart';
import 'app/router/app_router.dart';
import 'app/router/route_names.dart';
import 'core/constants/app_settings_keys.dart';
import 'core/database/app_database.dart';
import 'core/database/database_connection.dart';
import 'core/notifications/notification_service.dart';
import 'core/providers/core_providers.dart';
import 'core/security/app_lock_service.dart';
import 'core/security/encryption_key_service.dart';
import 'core/security/secure_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
  }

  runApp(
    ProviderScope(
      overrides: <Override>[
        appDatabaseProvider.overrideWithValue(database),
      ],
      child: BasirahApp(router: buildAppRouter(initialLocation: initialLocation)),
    ),
  );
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
