/// App entry point.
///
/// Responsibilities (plan section 7.1):
/// - Initialize Flutter binding.
/// - Open the encrypted local database (generating its key on first
///   launch).
/// - Decide the first route: onboarding on first launch, lock screen if
///   app lock is enabled, home otherwise.
/// - Provide the Riverpod root scope with the database overridden.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/basirah_app.dart';
import 'app/router/app_router.dart';
import 'app/router/route_names.dart';
import 'core/database/app_database.dart';
import 'core/database/database_connection.dart';
import 'core/providers/core_providers.dart';
import 'core/security/app_lock_service.dart';
import 'core/security/encryption_key_service.dart';
import 'core/security/secure_storage_service.dart';

const String _onboardingCompletedKey = 'basirah_onboarding_completed';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final SecureStorageService secureStorage = SecureStorageService();
  final EncryptionKeyService encryptionKeyService = EncryptionKeyService(secureStorage);
  final String databaseKey = await encryptionKeyService.getOrCreateDatabaseKey();

  final AppDatabase database = AppDatabase(openEncryptedConnection(databaseKey));

  final String? onboardingCompleted =
      await database.appSettingsDao.getValue(_onboardingCompletedKey);

  String initialLocation;
  if (onboardingCompleted != 'true') {
    initialLocation = RouteNames.onboarding;
  } else {
    final AppLockService appLockService = AppLockService(secureStorage);
    final bool lockEnabled = await appLockService.isAppLockEnabled();
    initialLocation = lockEnabled ? RouteNames.lock : RouteNames.home;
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
