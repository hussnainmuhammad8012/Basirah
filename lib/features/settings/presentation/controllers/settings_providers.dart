/// Riverpod providers wiring the Settings module together (plan section
/// 7.14).
///
/// Security-sensitive preferences (app lock, biometric toggle, PIN,
/// auto-lock duration) live in secure storage via [AppLockService] and
/// have no `Stream` API, so they are grouped into one [LockSettings]
/// snapshot behind a [FutureProvider] that screens invalidate after each
/// mutation. Everything else is a plain `app_settings` key watched via
/// the shared [appSettingValueProvider].
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/security/app_lock_service.dart';
import '../../data/services/data_management_service.dart';

class LockSettings {
  const LockSettings({
    required this.appLockEnabled,
    required this.biometricEnabled,
    required this.canCheckBiometrics,
    required this.hasPin,
    required this.autoLockDuration,
  });

  final bool appLockEnabled;
  final bool biometricEnabled;
  final bool canCheckBiometrics;
  final bool hasPin;
  final AutoLockDuration autoLockDuration;
}

final Provider<DataManagementService> dataManagementServiceProvider =
    Provider<DataManagementService>((Ref ref) => const DataManagementService());

final FutureProvider<LockSettings> lockSettingsProvider = FutureProvider<LockSettings>(
  (Ref ref) async {
    final AppLockService service = ref.watch(appLockServiceProvider);
    return LockSettings(
      appLockEnabled: await service.isAppLockEnabled(),
      biometricEnabled: await service.isBiometricUnlockEnabled(),
      canCheckBiometrics: await service.canCheckBiometrics(),
      hasPin: await service.hasPin(),
      autoLockDuration: await service.getAutoLockDuration(),
    );
  },
);
