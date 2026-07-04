/// Unit tests for [AppLockService] (plan sections 4.12 and 18).
///
/// Uses [FakeSecureStorageService] instead of the real
/// `flutter_secure_storage` platform channel, and relies on
/// [AppLockService.canCheckBiometrics]/[AppLockService.authenticate]
/// already catching platform-channel errors and returning `false` in a
/// plain `flutter_test` environment (no `local_auth` mock registered).
library;

import 'package:basirah/core/security/app_lock_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_secure_storage_service.dart';

void main() {
  late AppLockService service;

  setUp(() {
    service = AppLockService(FakeSecureStorageService());
  });

  test('app lock is disabled by default', () async {
    expect(await service.isAppLockEnabled(), isFalse);
  });

  test('setAppLockEnabled persists the value', () async {
    await service.setAppLockEnabled(true);
    expect(await service.isAppLockEnabled(), isTrue);

    await service.setAppLockEnabled(false);
    expect(await service.isAppLockEnabled(), isFalse);
  });

  test('biometric unlock defaults to enabled', () async {
    expect(await service.isBiometricUnlockEnabled(), isTrue);
  });

  test('setBiometricUnlockEnabled persists the value', () async {
    await service.setBiometricUnlockEnabled(false);
    expect(await service.isBiometricUnlockEnabled(), isFalse);
  });

  test('auto-lock duration defaults to immediately', () async {
    expect(await service.getAutoLockDuration(), AutoLockDuration.immediately);
  });

  test('setAutoLockDuration persists the chosen duration', () async {
    await service.setAutoLockDuration(AutoLockDuration.after5Minutes);
    expect(await service.getAutoLockDuration(), AutoLockDuration.after5Minutes);
  });

  test('no PIN is set by default', () async {
    expect(await service.hasPin(), isFalse);
    expect(await service.verifyPin('1234'), isFalse);
  });

  test('setPin then verifyPin succeeds for the correct PIN and fails for a wrong one', () async {
    await service.setPin('1234');

    expect(await service.hasPin(), isTrue);
    expect(await service.verifyPin('1234'), isTrue);
    expect(await service.verifyPin('4321'), isFalse);
  });

  test('setPin overwrites a previously set PIN', () async {
    await service.setPin('1111');
    await service.setPin('2222');

    expect(await service.verifyPin('1111'), isFalse);
    expect(await service.verifyPin('2222'), isTrue);
  });

  test('clearPin removes the PIN entirely', () async {
    await service.setPin('1234');
    await service.clearPin();

    expect(await service.hasPin(), isFalse);
    expect(await service.verifyPin('1234'), isFalse);
  });

  test('canCheckBiometrics and authenticate fail closed without a platform implementation', () async {
    expect(await service.canCheckBiometrics(), isFalse);
    expect(await service.authenticate(reason: 'test'), isFalse);
  });
}
