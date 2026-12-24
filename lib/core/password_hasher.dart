import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Нууц үгийг PBKDF2-HMAC-SHA256-аар хувиргана. Хэрэглэгч бүр санамсаргүй
/// salt-тай тул ижил нууц үг өөр hash өгнө. Сан руу зөвхөн hash, salt орно.
class PasswordHasher {
  const PasswordHasher({this.iterations = 10000});

  final int iterations;

  String newSalt() {
    final random = Random.secure();
    return base64Encode(List.generate(16, (_) => random.nextInt(256)));
  }

  String hash(String password, String salt) {
    final hmac = Hmac(sha256, utf8.encode(password));
    // PBKDF2-ийн 1-р блок (32 байт): U1 = HMAC(salt || 1), Un = HMAC(Un-1), XOR.
    var u = hmac.convert([...base64Decode(salt), 0, 0, 0, 1]).bytes;
    final result = List<int>.of(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= u[j];
      }
    }
    return base64Encode(result);
  }

  bool verify(String password, String salt, String expected) {
    final actual = hash(password, salt);
    if (actual.length != expected.length) return false;
    var diff = 0;
    for (var i = 0; i < actual.length; i++) {
      diff |= actual.codeUnitAt(i) ^ expected.codeUnitAt(i);
    }
    return diff == 0;
  }
}
