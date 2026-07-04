/// Passphrase-based authenticated encryption for backup payloads (plan
/// section 4.11: "Use authenticated encryption, for example AES-GCM via
/// `cryptography`").
///
/// A random 16-byte salt is generated per encryption and stored alongside
/// the ciphertext (salts are not secret). PBKDF2-HMAC-SHA256 with a high
/// iteration count derives a 256-bit key from the user's passphrase;
/// AES-256-GCM then encrypts the payload, binding confidentiality and
/// integrity together (a tampered or truncated backup file fails to
/// decrypt rather than silently producing garbage data).
library;

import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

class BackupCryptoService {
  const BackupCryptoService();

  static const int _saltLength = 16;
  static const int _pbkdf2Iterations = 200000;
  static const int _keyBits = 256;

  AesGcm get _cipher => AesGcm.with256bits();

  Pbkdf2 get _kdf => Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: _pbkdf2Iterations,
        bits: _keyBits,
      );

  /// Encrypts [plainBytes] with a key derived from [passphrase].
  ///
  /// Returns `salt (16 bytes) + nonce + cipherText + mac`, all of which is
  /// safe to store as one opaque blob — [decrypt] reverses this exactly.
  Future<Uint8List> encrypt(Uint8List plainBytes, String passphrase) async {
    final Random random = Random.secure();
    final Uint8List saltBytes =
        Uint8List.fromList(List<int>.generate(_saltLength, (_) => random.nextInt(256)));

    final SecretKey secretKey = await _kdf.deriveKeyFromPassword(
      password: passphrase,
      nonce: saltBytes,
    );

    final SecretBox box = await _cipher.encrypt(plainBytes, secretKey: secretKey);
    final Uint8List boxBytes = box.concatenation();

    final Uint8List output = Uint8List(saltBytes.length + boxBytes.length);
    output.setAll(0, saltBytes);
    output.setAll(saltBytes.length, boxBytes);
    return output;
  }

  /// Reverses [encrypt]. Throws [SecretBoxAuthenticationError] if
  /// [passphrase] is wrong or the data has been corrupted/tampered with.
  Future<Uint8List> decrypt(Uint8List combined, String passphrase) async {
    if (combined.length <= _saltLength) {
      throw ArgumentError('Encrypted backup payload is too short to contain a valid salt.');
    }
    final Uint8List saltBytes = combined.sublist(0, _saltLength);
    final Uint8List boxBytes = combined.sublist(_saltLength);

    final SecretKey secretKey = await _kdf.deriveKeyFromPassword(
      password: passphrase,
      nonce: saltBytes,
    );

    final SecretBox box = SecretBox.fromConcatenation(
      boxBytes,
      nonceLength: _cipher.nonceLength,
      macLength: _cipher.macAlgorithm.macLength,
    );

    final List<int> clearBytes = await _cipher.decrypt(box, secretKey: secretKey);
    return Uint8List.fromList(clearBytes);
  }
}
