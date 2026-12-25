import 'package:sqflite/sqflite.dart';

import '../../models/app_user.dart';

class UserDao {
  UserDao(this._db);

  final Database _db;

  Future<AppUser?> findById(String id) async {
    final rows = await _db.query('users', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  Future<AppUser?> findByPhone(String phone) async {
    final rows = await _db.query('users', where: 'phone = ?', whereArgs: [phone]);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  /// Нэвтрэлт шалгахад л хэрэглэнэ — hash-ийг [AppUser] загварт оруулахгүй.
  Future<({String hash, String salt})?> credentials(String phone) async {
    final rows = await _db.query('users',
        columns: ['password_hash', 'password_salt'], where: 'phone = ?', whereArgs: [phone]);
    if (rows.isEmpty || rows.first['password_hash'] == null) return null;
    return (
      hash: rows.first['password_hash'] as String,
      salt: rows.first['password_salt'] as String,
    );
  }

  Future<void> save(AppUser user, {required String hash, required String salt}) =>
      _db.transaction((txn) async {
        await upsertUser(txn, user);
        await txn.update('users', {'password_hash': hash, 'password_salt': salt},
            where: 'id = ?', whereArgs: [user.id]);
      });
}

/// Утсаар нь олж шинэчилнэ, байхгүй бол нэмнэ. Локал бүртгэл үүлэн uid авахад
/// id солигдоно — ON UPDATE CASCADE тул ачаанууд нь дагана.
Future<void> upsertUser(Transaction txn, AppUser user) async {
  final updated =
      await txn.update('users', user.toMap(), where: 'phone = ?', whereArgs: [user.phone]);
  if (updated == 0) await txn.insert('users', user.toMap());
}
