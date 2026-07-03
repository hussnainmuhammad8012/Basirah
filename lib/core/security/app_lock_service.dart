/// Manages the optional app-lock preference and biometric/PIN unlock.
///
/// This is an initial, minimal implementation covering storage of the lock
/// preference. The full lock screen flow, PIN fallback UI, and auto-lock
/// timeout behavior are scheduled for Phase 9 ("Polish, Accessibility, and
/// Security Hardening") per docs/basirah_complete_implementation_plan.md.
/// See docs/local/ai_handoff_notes.md for current status.
library;

import 'package:local_auth/local_auth.dart';

import 'secure_storage_service.dart';

class AppLockService {
  AppLockService(this._secureStorage, {LocalAuthentication? localAuth})
      : _localAuth = localAuth ?? LocalAuthentication();

  static const String _appLockEnabledKey = 'basirah_app_lock_enabled';

  final SecureStorageService _secureStorage;
  final LocalAuthentication _localAuth;

  Future<bool> isAppLockEnabled() async {
    final String? value = await _secureStorage.read(_appLockEnabledKey);
    return value == 'true';
  }

  Future<void> setAppLockEnabled(bool enabled) async {
    await _secureStorage.write(_appLockEnabledKey, enabled.toString());
  }

  Future<bool> canCheckBiometrics() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate({required String reason}) async {
    try {
      return await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}
