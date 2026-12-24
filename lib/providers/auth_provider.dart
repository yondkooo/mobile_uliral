import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';
import '../data/auth_repository.dart';
import '../models/app_user.dart';

/// Нэвтрэлтийн төлөв. Router үүнийг сонсож redirect-ээ дахин шалгана.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  AppUser? _user;
  bool _busy = false;
  String? _error;

  AppUser? get user => _user;
  bool get busy => _busy;
  String? get error => _error;

  Future<void> restore() async {
    _user = await _repository.restore();
    notifyListeners();
  }

  Future<void> login(String phone, String password) =>
      _run(() => _repository.login(phone, password));

  Future<void> register(String name, String phone, String password) =>
      _run(() => _repository.register(name: name, phone: phone, password: password));

  Future<void> logout() async {
    await _repository.logout();
    _user = null;
    notifyListeners();
  }

  /// Нэвтрэх ↔ бүртгүүлэх дэлгэц солигдоход өмнөх алдааг арилгана.
  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> _run(Future<AppUser> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      _user = await action();
    } catch (e) {
      _error = errorMessage(e);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
