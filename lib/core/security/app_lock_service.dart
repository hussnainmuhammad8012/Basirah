/// Manages the optional app-lock preference, PIN fallback, biometric
/// unlock preference, and auto-lock duration (plan section 4.12 and
/// 7.14, "Privacy & security").
///
/// Everything here is security-sensitive, so it is stored in
/// [SecureStorageService] (OS Keystore/Keychain-backed) rather than the
/// plain `app_settings` table. The PIN itself is never stored directly:
/// only a salted SHA-256 hash, via the `cryptography` package (already a
/// dependency for backup encryption; see plan section 4.15's package
/// abstraction rule for why no new dependency was added for this).
library;

import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:local_auth/local_auth.dart';

import 'secure_storage_service.dart';

/// How long the app may sit in the background before returning to it
/// requires unlocking again. `Duration.zero` means "lock immediately".
enum AutoLockDuration {
  immediately(Duration.zero),
  after1Minute(Duration(minutes: 1)),
  after5Minutes(Duration(minutes: 5)),
  after15Minutes(Duration(minutes: 15)),
  never(Duration(days: 36500));

  const AutoLockDuration(this.duration);

  final Duration duration;

  String get label => switch (this) {
        AutoLockDuration.immediately => 'Immediately',
        AutoLockDuration.after1Minute => 'After 1 minute',
        AutoLockDuration.after5Minutes => 'After 5 minutes',
        AutoLockDuration.after15Minutes => 'After 15 minutes',
        AutoLockDuration.never => 'Never',
      };
}

class AppLockService {
  AppLockService(this._secureStorage, {LocalAuthentication? localAuth})
      : _localAuth = localAuth ?? LocalAuthentication();

  static const String _appLockEnabledKey = 'basirah_app_lock_enabled';
  static const String _biometricEnabledKey = 'basirah_biometric_unlock_enabled';
  static const String _autoLockKey = 'basirah_auto_lock_duration_index';
  static const String _pinHashKey = 'basirah_app_pin_hash';
  static const String _pinSaltKey = 'basirah_app_pin_salt';

  final SecureStorageService _secureStorage;
  final LocalAuthentication _localAuth;

  Future<bool> isAppLockEnabled() async {
    final String? value = await _secureStorage.read(_appLockEnabledKey);
    return value == 'true';
  }

  Future<void> setAppLockEnabled(bool enabled) async {
    await _secureStorage.write(_appLockEnabledKey, enabled.toString());
  }

  /// Default `true`: if biometrics are available, prefer them over typing
  /// a PIN every time.
  Future<bool> isBiometricUnlockEnabled() async {
    final String? value = await _secureStorage.read(_biometricEnabledKey);
    return value != 'false';
  }

  Future<void> setBiometricUnlockEnabled(bool enabled) async {
    await _secureStorage.write(_biometricEnabledKey, enabled.toString());
  }

  Future<AutoLockDuration> getAutoLockDuration() async {
    final String? value = await _secureStorage.read(_autoLockKey);
    final int? index = value == null ? null : int.tryParse(value);
    if (index == null || index < 0 || index >= AutoLockDuration.values.length) {
      return AutoLockDuration.immediately;
    }
    return AutoLockDuration.values[index];
  }

  Future<void> setAutoLockDuration(AutoLockDuration duration) async {
    await _secureStorage.write(_autoLockKey, duration.index.toString());
  }

  Future<bool> hasPin() => _secureStorage.containsKey(_pinHashKey);

  /// Hashes and stores [pin] (salted SHA-256). Replaces any existing PIN.
  Future<void> setPin(String pin) async {
    final String salt = _generateRandomPassphrase(length: 16);
    final String hash = await _hashPin(pin, salt);
    await _secureStorage.write(_pinSaltKey, salt);
    await _secureStorage.write(_pinHashKey, hash);
  }

  Future<bool> verifyPin(String pin) async {
    final String? salt = await _secureStorage.read(_pinSaltKey);
    final String? expectedHash = await _secureStorage.read(_pinHashKey);
    if (salt == null || expectedHash == null) {
      return false;
    }
    final String actualHash = await _hashPin(pin, salt);
    return actualHash == expectedHash;
  }

  Future<void> clearPin() async {
    await _secureStorage.delete(_pinHashKey);
    await _secureStorage.delete(_pinSaltKey);
  }

  Future<bool> canCheckBiometrics() async {
    try {
      final bool supported = await _localAuth.isDeviceSupported();
      final bool canCheck = await _localAuth.canCheckBiometrics;
      return supported && canCheck;
    } catch (_) {
      return false;
    }
  }

  /// Prompts biometric authentication only (no OS device-credential
  /// fallback dialog) — the app has its own PIN fallback UI instead.
  Future<bool> authenticate({required String reason}) async {
    try {
      return await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  Future<String> _hashPin(String pin, String salt) async {
    final Sha256 sha256 = Sha256();
    final Hash digest = await sha256.hash(utf8.encode('$salt:$pin'));
    return base64Encode(digest.bytes);
  }

  String _generateRandomPassphrase({int length = 48}) {
    const String chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final Random random = Random.secure();
    return List<String>.generate(
      length,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
  }
}
