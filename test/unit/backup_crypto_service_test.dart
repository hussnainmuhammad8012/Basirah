/// Unit tests for [BackupCryptoService] (plan sections 4.11 and 18).
library;

import 'dart:typed_data';

import 'package:basirah/features/backup_restore/data/services/backup_crypto_service.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const BackupCryptoService service = BackupCryptoService();

  test('decrypt reverses encrypt with the same passphrase', () async {
    final Uint8List plainBytes = Uint8List.fromList('hello basirah backup'.codeUnits);

    final Uint8List encrypted = await service.encrypt(plainBytes, 'correct horse battery staple');
    final Uint8List decrypted = await service.decrypt(encrypted, 'correct horse battery staple');

    expect(decrypted, plainBytes);
  });

  test('encrypting the same bytes twice produces different ciphertext (random salt/nonce)', () async {
    final Uint8List plainBytes = Uint8List.fromList('same content'.codeUnits);

    final Uint8List first = await service.encrypt(plainBytes, 'a passphrase');
    final Uint8List second = await service.encrypt(plainBytes, 'a passphrase');

    expect(first, isNot(equals(second)));
  });

  test('decrypting with the wrong passphrase throws SecretBoxAuthenticationError', () async {
    final Uint8List plainBytes = Uint8List.fromList('sensitive data'.codeUnits);
    final Uint8List encrypted = await service.encrypt(plainBytes, 'right passphrase');

    expect(
      () => service.decrypt(encrypted, 'wrong passphrase'),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
  });

  test('decrypting truncated/corrupted data throws instead of returning garbage', () async {
    final Uint8List plainBytes = Uint8List.fromList('data'.codeUnits);
    final Uint8List encrypted = await service.encrypt(plainBytes, 'passphrase');
    final Uint8List corrupted = Uint8List.fromList(encrypted)..[encrypted.length - 1] ^= 0xFF;

    expect(
      () => service.decrypt(corrupted, 'passphrase'),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
  });

  test('rejects payloads too short to contain a salt', () {
    expect(
      () => service.decrypt(Uint8List(4), 'passphrase'),
      throwsA(isA<ArgumentError>()),
    );
  });
}
