import 'package:cargo_app/core/app_exception.dart';
import 'package:cargo_app/core/password_hasher.dart';
import 'package:cargo_app/data/auth_repository.dart';
import 'package:cargo_app/data/local/app_database.dart';
import 'package:cargo_app/data/local/parcel_dao.dart';
import 'package:cargo_app/data/local/session_storage.dart';
import 'package:cargo_app/data/local/user_dao.dart';
import 'package:cargo_app/data/parcel_repository.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/parcel.dart';
import 'package:cargo_app/models/parcel_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  const hasher = PasswordHasher(iterations: 10);
  late Database db;
  late AuthRepository auth;
  late ParcelDao dao;
  late ParcelRepository parcels;
  late AppUser user;
  late AppUser admin;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await openAppDatabase(
        factory: databaseFactoryFfi, path: inMemoryDatabasePath, hasher: hasher);
    auth = AuthRepository(UserDao(db), MemorySessionStorage(), hasher: hasher);
    dao = ParcelDao(db);
    parcels = ParcelRepository(dao);
    user = await auth.register(name: 'Бат', phone: '88112233', password: 'secret1');
    admin = await auth.login(seedAdminPhone, seedAdminPassword);
  });

  tearDown(() => db.close());

  final throwsApp = throwsA(isA<AppException>());

  Future<Parcel> add([String code = 'ab12345678']) async {
    await parcels.create(user, trackCode: code, description: 'Гутал');
    return (await parcels.myParcels(user)).firstWhere((p) => p.trackCode == code.toUpperCase());
  }

  test('PBKDF2 стандарт вектортой таарна', () {
    // password="password", salt="salt", c=1, dkLen=32
    expect(const PasswordHasher(iterations: 1).hash('password', 'c2FsdA=='),
        'Eg+2z/z4syxD5yJSVsT4N6hlSMkszDVICAWYfLcL4Xs=');
  });

  test('бүртгэл: user роль, hash, давхар утас, буруу нууц үг', () async {
    expect(user.role, UserRole.user);
    expect(admin.role, UserRole.admin);
    final row = (await db.query('users', where: 'phone = ?', whereArgs: ['88112233'])).single;
    expect(row.values, isNot(contains('secret1')));
    expect(auth.register(name: 'Дорж', phone: '88112233', password: 'secret2'), throwsApp);
    expect(auth.login('88112233', 'wrong-password'), throwsApp);
  });

  test('session сэргээж, гарахад цэвэрлэнэ', () async {
    await auth.login('88112233', 'secret1');
    expect((await auth.restore())?.id, user.id);
    await auth.logout();
    expect(await auth.restore(), isNull);
  });

  test('трак код том үсгээр, давхардахгүй', () async {
    expect((await add()).trackCode, 'AB12345678');
    expect(parcels.create(user, trackCode: 'AB12345678', description: 'x'), throwsApp);
  });

  test('бүтэн урсгал: бүртгүүлсэн → олгосон', () async {
    final id = (await add()).id;
    await parcels.changeStatus(admin, id, ParcelStatus.arrived);
    expect(parcels.changeStatus(admin, id, ParcelStatus.inTransit), throwsApp);
    await parcels.setWeight(admin, id, 2.5);
    for (final s in [ParcelStatus.inTransit, ParcelStatus.inUb, ParcelStatus.delivered]) {
      await parcels.changeStatus(admin, id, s);
    }
    final done = await parcels.getById(user, id);
    expect(done.price, 8500);
    expect(done.history.map((e) => e.status), ParcelStatus.values);
    expect(parcels.delete(user, id), throwsApp);
  });

  test('түүх бичигдэхгүй бол төлөв ч буцна (transaction)', () async {
    final id = (await add()).id;
    // UNIQUE(parcel_id, status) зөрчүүлж түүхийн insert-ийг унагана.
    await db.insert('status_history', {'parcel_id': id, 'status': 'arrived', 'changed_at': 0});
    await expectLater(parcels.changeStatus(admin, id, ParcelStatus.arrived), throwsA(anything));
    expect((await parcels.getById(user, id)).status, ParcelStatus.registered);
  });

  test('хэрэглэгч бусдын ачааг харахгүй, админы жагсаалтад хандахгүй', () async {
    final id = (await add()).id;
    final other = await auth.register(name: 'Сараа', phone: '88445566', password: 'secret1');
    expect(await parcels.myParcels(other), isEmpty);
    expect(parcels.getById(other, id), throwsApp);
    expect(() => parcels.search(other), throwsApp);
  });

  test('админ: код, утсаар хайх, төлвөөр шүүх, тоо', () async {
    final id = (await add('AAAA11112222')).id;
    await add('BBBB33334444');
    await parcels.changeStatus(admin, id, ParcelStatus.arrived);
    expect(await parcels.search(admin, query: 'aaaa'), hasLength(1));
    expect(await parcels.search(admin, query: '8811'), hasLength(2));
    expect(await parcels.search(admin, query: "%' OR 1=1 --"), isEmpty);
    final arrived = await parcels.search(admin, status: ParcelStatus.arrived);
    expect(arrived.single.ownerName, 'Бат');
    final counts = await parcels.countByStatus(admin);
    expect(counts[ParcelStatus.arrived], 1);
    expect(counts[ParcelStatus.registered], 1);
    expect(counts[ParcelStatus.delivered], 0);
  });

  test('үүлнээс татахад id хадгалагдаж, байхгүй болсон нь устана', () async {
    final keep = await add('AAAA11112222');
    await add('BBBB33334444');
    final cloudUser = AppUser(id: 'uid-1', name: 'Бат', phone: user.phone, role: UserRole.user);
    await dao.replaceAll([cloudUser], [
      Parcel(
        id: 0,
        trackCode: keep.trackCode,
        description: 'Шинэ',
        ownerId: 'uid-1',
        status: ParcelStatus.registered,
        createdAt: keep.createdAt,
        history: [StatusEvent(ParcelStatus.registered, keep.createdAt)],
      ),
    ], ownerId: 'uid-1');
    final left = (await parcels.myParcels(cloudUser)).single;
    expect(left.id, keep.id);
    expect(left.description, 'Шинэ');
  });
}
