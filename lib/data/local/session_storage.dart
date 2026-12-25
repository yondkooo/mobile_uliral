import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Нэвтэрсэн хэрэглэгчийн id-г хадгална (нууц үгийг хэзээ ч хадгалахгүй).
abstract interface class SessionStorage {
  Future<String?> read();
  Future<void> write(String userId);
  Future<void> clear();
}

/// Android Keystore-оор шифрлэгдэнэ.
class SecureSessionStorage implements SessionStorage {
  static const _key = 'session_user_id';
  final _storage = const FlutterSecureStorage();

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String userId) => _storage.write(key: _key, value: userId);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// Тестэд ашиглана.
class MemorySessionStorage implements SessionStorage {
  String? _userId;

  @override
  Future<String?> read() async => _userId;

  @override
  Future<void> write(String userId) async => _userId = userId;

  @override
  Future<void> clear() async => _userId = null;
}
