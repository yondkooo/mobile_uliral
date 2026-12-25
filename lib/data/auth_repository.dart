import '../core/app_exception.dart';
import '../core/password_hasher.dart';
import '../core/validators.dart';
import '../models/app_user.dart';
import 'firebase/cargo_cloud.dart';
import 'local/session_storage.dart';
import 'local/user_dao.dart';

/// Бүртгэл, нэвтрэлт. [cloud] null бол зөвхөн SQLite дээр ажиллана.
class AuthRepository {
  AuthRepository(this._users, this._session,
      {this.cloud, this.hasher = const PasswordHasher()});

  final UserDao _users;
  final SessionStorage _session;
  final CargoCloud? cloud;
  final PasswordHasher hasher;

  /// Роль параметр байхгүй: аппаас бүртгүүлсэн хүн үргэлж «Хэрэглэгч».
  Future<AppUser> register(
      {required String name, required String phone, required String password}) async {
    name = name.trim();
    phone = phone.trim();
    final invalid = validateName(name) ?? validatePhone(phone) ?? validatePassword(password);
    if (invalid != null) throw AppException(invalid);
    if (await _users.findByPhone(phone) != null) {
      throw const AppException('Энэ утас бүртгэлтэй байна');
    }
    final user = await cloud?.register(name: name, phone: phone, password: password) ??
        AppUser(
          id: 'local-${DateTime.now().microsecondsSinceEpoch}',
          name: name,
          phone: phone,
          role: UserRole.user,
        );
    return _startSession(user, password);
  }

  /// Үүлээр шалгана; интернэтгүй бол өмнө нь энэ төхөөрөмжид нэвтэрсэн
  /// хэрэглэгчийг локал hash-аар шалгана.
  Future<AppUser> login(String phone, String password) async {
    phone = phone.trim();
    try {
      final user = await cloud?.login(phone, password);
      if (user != null) return await _startSession(user, password);
    } on OfflineException {
      if (await _users.credentials(phone) == null) rethrow;
    }

    final saved = await _users.credentials(phone);
    if (saved == null || !hasher.verify(password, saved.salt, saved.hash)) {
      throw const AppException('Утас эсвэл нууц үг буруу');
    }
    final user = (await _users.findByPhone(phone))!;
    await _session.write(user.id);
    return user;
  }

  /// Апп дахин нээгдэхэд өмнөх хэрэглэгчийг сэргээнэ.
  Future<AppUser?> restore() async {
    final id = await _session.read();
    return id == null ? null : _users.findById(id);
  }

  Future<void> logout() async {
    await _session.clear();
    await cloud?.logout();
  }

  Future<AppUser> _startSession(AppUser user, String password) async {
    final salt = hasher.newSalt();
    await _users.save(user, hash: hasher.hash(password, salt), salt: salt);
    await _session.write(user.id);
    return user;
  }
}
