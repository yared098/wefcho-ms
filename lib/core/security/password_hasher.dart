import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Salted PBKDF2-HMAC-SHA256 password hasher for offline desktop auth.
class PasswordHasher {
  PasswordHasher._();

  static const int _iterations = 60000;
  static const int _keyLength = 32;
  static const int _saltLength = 16;

  /// Generates a cryptographically secure random base64 salt.
  static String generateSalt() {
    final Random random = Random.secure();
    final Uint8List bytes = Uint8List(_saltLength);
    for (int i = 0; i < _saltLength; i++) {
      bytes[i] = random.nextInt(256);
    }
    return base64Encode(bytes);
  }

  /// Hashes [password] with [salt] using PBKDF2-HMAC-SHA256.
  static String hashPassword(String password, String salt) {
    final List<int> passwordBytes = utf8.encode(password);
    final List<int> saltBytes = base64Decode(salt);
    final Uint8List derived = _pbkdf2(
      passwordBytes: passwordBytes,
      saltBytes: saltBytes,
      iterations: _iterations,
      keyLength: _keyLength,
    );
    return base64Encode(derived);
  }

  /// Verifies [password] against [expectedHash] and [salt] in constant time.
  static bool verifyPassword({
    required String password,
    required String salt,
    required String expectedHash,
  }) {
    final String actualHash = hashPassword(password, salt);
    final List<int> a = utf8.encode(actualHash);
    final List<int> b = utf8.encode(expectedHash);
    if (a.length != b.length) return false;
    int diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static Uint8List _pbkdf2({
    required List<int> passwordBytes,
    required List<int> saltBytes,
    required int iterations,
    required int keyLength,
  }) {
    final Hmac hmac = Hmac(sha256, passwordBytes);
    final int hashLength = 32;
    final int blockCount = (keyLength / hashLength).ceil();
    final BytesBuilder output = BytesBuilder(copy: false);

    for (int block = 1; block <= blockCount; block++) {
      final Uint8List blockIndex = Uint8List(4)
        ..[0] = (block >> 24) & 0xff
        ..[1] = (block >> 16) & 0xff
        ..[2] = (block >> 8) & 0xff
        ..[3] = block & 0xff;

      final List<int> firstInput = <int>[...saltBytes, ...blockIndex];
      List<int> u = hmac.convert(firstInput).bytes;
      final Uint8List t = Uint8List.fromList(u);

      for (int i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (int j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      output.add(t);
    }

    final Uint8List full = output.toBytes();
    return Uint8List.sublistView(full, 0, keyLength);
  }
}
