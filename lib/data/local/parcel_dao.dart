import 'package:sqflite/sqflite.dart';

import '../../core/app_exception.dart';
import '../../models/app_user.dart';
import '../../models/parcel.dart';
import '../../models/parcel_status.dart';
import 'user_dao.dart';

/// parcels, status_history хүснэгтийн бүх SQL энд. Утгыг үргэлж `?`-ээр дамжуулна.
class ParcelDao {
  ParcelDao(this._db);

  final Database _db;

  static const _select = '''
    SELECT p.*, u.name AS owner_name, u.phone AS owner_phone
    FROM parcels p JOIN users u ON u.id = p.owner_id''';
  static const _newestFirst = 'ORDER BY p.created_at DESC, p.id DESC';

  Future<List<Parcel>> byOwner(String ownerId) async {
    final rows = await _db.rawQuery('$_select WHERE p.owner_id = ? $_newestFirst', [ownerId]);
    return rows.map(Parcel.fromMap).toList();
  }

  /// Админы хайлт: трак код эсвэл эзний утасны хэсэг, мөн төлөв.
  Future<List<Parcel>> search({String query = '', ParcelStatus? status}) async {
    final where = <String>[];
    final args = <Object?>[];
    final q = query.trim();
    if (q.isNotEmpty) {
      // instr нь LIKE-аас ялгаатай нь %, _ тэмдэгтийг тусгайлан үздэггүй.
      where.add('(instr(p.track_code, ?) > 0 OR instr(u.phone, ?) > 0)');
      args.addAll([q.toUpperCase(), q]);
    }
    if (status != null) {
      where.add('p.status = ?');
      args.add(status.name);
    }
    final clause = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
    final rows = await _db.rawQuery('$_select $clause $_newestFirst', args);
    return rows.map(Parcel.fromMap).toList();
  }

  Future<Map<ParcelStatus, int>> countByStatus() async {
    final rows = await _db.rawQuery('SELECT status, COUNT(*) AS n FROM parcels GROUP BY status');
    final counts = {for (final s in ParcelStatus.values) s: 0};
    for (final row in rows) {
      counts[ParcelStatus.values.byName(row['status'] as String)] = row['n'] as int;
    }
    return counts;
  }

  /// Ачаа + төлөвийн түүх.
  Future<Parcel?> findById(int id) async {
    final rows = await _db.rawQuery('$_select WHERE p.id = ?', [id]);
    if (rows.isEmpty) return null;
    final events = await _db.query('status_history',
        where: 'parcel_id = ?', whereArgs: [id], orderBy: 'changed_at, id');
    return Parcel.fromMap(rows.first, history: [
      for (final e in events)
        StatusEvent(
          ParcelStatus.values.byName(e['status'] as String),
          DateTime.fromMillisecondsSinceEpoch(e['changed_at'] as int),
        ),
    ]);
  }

  Future<bool> trackCodeExists(String trackCode) async {
    final rows = await _db.query('parcels',
        columns: ['id'], where: 'track_code = ?', whereArgs: [trackCode]);
    return rows.isNotEmpty;
  }

  Future<int> insert(Parcel parcel) => _guardDuplicate(() => _db.transaction((txn) async {
        final id = await txn.insert('parcels', parcel.toMap());
        await _insertHistory(txn, id, parcel.history);
        return id;
      }));

  Future<void> updateDetails(int id, {required String trackCode, required String description}) =>
      _guardDuplicate(() => _db.update(
          'parcels', {'track_code': trackCode, 'description': description},
          where: 'id = ?', whereArgs: [id]));

  Future<void> updateWeight(int id, {required double weightKg, required int price}) =>
      _db.update('parcels', {'weight_kg': weightKg, 'price': price},
          where: 'id = ?', whereArgs: [id]);

  /// Төлөв ба түүхийг НЭГ transaction-д бичнэ: аль нэг нь унавал хоёулаа буцна.
  Future<void> updateStatus(int id, {required ParcelStatus from, required StatusEvent event}) =>
      _db.transaction((txn) async {
        final changed = await txn.update('parcels', {'status': event.status.name},
            where: 'id = ? AND status = ?', whereArgs: [id, from.name]);
        if (changed == 0) throw const AppException('Төлөв өөрчлөгдсөн байна. Шинэчилнэ үү');
        await _insertHistory(txn, id, [event]);
      });

  Future<void> delete(int id) => _db.delete('parcels', where: 'id = ?', whereArgs: [id]);

  /// Үүлнээс татсан өгөгдлөөр локал санг тааруулна. [ownerId] өгвөл зөвхөн тэр
  /// хэрэглэгчийн ачаа, null бол (админ) бүх ачаа хамаарна.
  Future<void> replaceAll(List<AppUser> users, List<Parcel> parcels, {String? ownerId}) =>
      _db.transaction((txn) async {
        for (final user in users) {
          await upsertUser(txn, user);
        }
        final local = await txn.query('parcels',
            columns: ['id', 'track_code'],
            where: ownerId == null ? null : 'owner_id = ?',
            whereArgs: ownerId == null ? null : [ownerId]);
        final remoteCodes = {for (final p in parcels) p.trackCode};
        for (final row in local) {
          if (!remoteCodes.contains(row['track_code'])) {
            await txn.delete('parcels', where: 'id = ?', whereArgs: [row['id']]);
          }
        }
        for (final parcel in parcels) {
          // id-г хадгалахын тулд устгаад нэмэхгүй, трак кодоор нь шинэчилнэ.
          final rows = await txn.query('parcels',
              columns: ['id'], where: 'track_code = ?', whereArgs: [parcel.trackCode]);
          final int id;
          if (rows.isEmpty) {
            id = await txn.insert('parcels', parcel.toMap());
          } else {
            id = rows.first['id'] as int;
            await txn.update('parcels', parcel.toMap(), where: 'id = ?', whereArgs: [id]);
            await txn.delete('status_history', where: 'parcel_id = ?', whereArgs: [id]);
          }
          await _insertHistory(txn, id, parcel.history);
        }
      });

  Future<void> _insertHistory(Transaction txn, int parcelId, List<StatusEvent> events) async {
    for (final e in events) {
      await txn.insert('status_history', {
        'parcel_id': parcelId,
        'status': e.status.name,
        'changed_at': e.at.millisecondsSinceEpoch,
      });
    }
  }

  Future<T> _guardDuplicate<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) throw duplicateTrackCode;
      rethrow;
    }
  }
}

const duplicateTrackCode = AppException('Энэ трак код бүртгэлтэй байна');
