/// Root dependency-injection providers shared across features.
///
/// The database instance is created asynchronously in `main.dart` (it needs
/// the encryption key before it can open) and injected via
/// `ProviderScope(overrides: ...)`. Every other provider here derives from
/// it, so features never construct `AppDatabase`/DAOs themselves (plan
/// section 5.2, dependency direction).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/daos/app_settings_dao.dart';
import '../database/daos/days_dao.dart';
import '../database/daos/goals_dao.dart';
import '../database/daos/requirements_dao.dart';
import '../database/daos/metrics_dao.dart';
import '../database/daos/urge_logs_dao.dart';
import '../haptics/haptics_service.dart';
import '../notifications/notification_service.dart';
import '../security/app_lock_service.dart';
import '../security/encryption_key_service.dart';
import '../security/privacy_screen_service.dart';
import '../security/secure_storage_service.dart';

final Provider<SecureStorageService> secureStorageServiceProvider =
    Provider<SecureStorageService>((Ref ref) => SecureStorageService());

final Provider<EncryptionKeyService> encryptionKeyServiceProvider =
    Provider<EncryptionKeyService>(
  (Ref ref) => EncryptionKeyService(ref.watch(secureStorageServiceProvider)),
);

final Provider<AppLockService> appLockServiceProvider = Provider<AppLockService>(
  (Ref ref) => AppLockService(ref.watch(secureStorageServiceProvider)),
);

final Provider<PrivacyScreenService> privacyScreenServiceProvider =
    Provider<PrivacyScreenService>((Ref ref) => const PrivacyScreenService());

/// Overridden in `main.dart` once the encrypted database has been opened.
final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>((Ref ref) {
  throw UnimplementedError(
    'appDatabaseProvider must be overridden in main.dart after the '
    'encrypted database connection is opened.',
  );
});

final Provider<GoalsDao> goalsDaoProvider =
    Provider<GoalsDao>((Ref ref) => ref.watch(appDatabaseProvider).goalsDao);

final Provider<RequirementsDao> requirementsDaoProvider = Provider<RequirementsDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).requirementsDao,
);

final Provider<AppSettingsDao> appSettingsDaoProvider = Provider<AppSettingsDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).appSettingsDao,
);

final Provider<DaysDao> daysDaoProvider =
    Provider<DaysDao>((Ref ref) => ref.watch(appDatabaseProvider).daysDao);

final Provider<NotificationService> notificationServiceProvider =
    Provider<NotificationService>((Ref ref) => NotificationService());

final Provider<UrgeLogsDao> urgeLogsDaoProvider =
    Provider<UrgeLogsDao>((Ref ref) => ref.watch(appDatabaseProvider).urgeLogsDao);

final Provider<HapticsService> hapticsServiceProvider =
    Provider<HapticsService>((Ref ref) => HapticsService());

final Provider<MetricsDao> metricsDaoProvider =
    Provider<MetricsDao>((Ref ref) => ref.watch(appDatabaseProvider).metricsDao);
