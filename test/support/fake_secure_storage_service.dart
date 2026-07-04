/// An in-memory [SecureStorageService] for tests, so [AppLockService] (and
/// anything else built on secure storage) can be unit-tested without
/// mocking the `flutter_secure_storage` platform channel.
///
/// Overrides every public method instead of touching the private
/// `FlutterSecureStorage` field the base class holds, so that field is
/// simply never used.
library;

import 'package:basirah/core/security/secure_storage_service.dart';

class FakeSecureStorageService extends SecureStorageService {
  final Map<String, String> _store = <String, String>{};

  @override
  Future<String?> read(String key) async => _store[key];

  @override
  Future<void> write(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _store.remove(key);
  }

  @override
  Future<bool> containsKey(String key) async => _store.containsKey(key);
}
