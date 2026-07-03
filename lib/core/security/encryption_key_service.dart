/// Generates and retrieves the database encryption passphrase.
///
/// On first launch, a random 256-bit passphrase is generated and stored in
/// the platform secure storage (Android Keystore / iOS Keychain). The
/// passphrase never leaves the device and is never hardcoded, per the
/// security plan (section 4.4 and 12.2).
library;

import 'dart:math';

import '../constants/app_constants.dart';
import 'secure_storage_service.dart';

class EncryptionKeyService {
  EncryptionKeyService(this._secureStorage);

  final SecureStorageService _secureStorage;

  /// Returns the existing database encryption key, generating and
  /// persisting a new one on first launch.
  Future<String> getOrCreateDatabaseKey() async {
    final String? existing =
        await _secureStorage.read(AppConstants.secureStorageDbKeyName);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }

    final String generated = _generateRandomPassphrase();
    await _secureStorage.write(AppConstants.secureStorageDbKeyName, generated);
    return generated;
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
