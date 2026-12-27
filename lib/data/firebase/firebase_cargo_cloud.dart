import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/app_exception.dart';
import '../../models/app_user.dart';
import '../../models/parcel.dart';
import '../../models/parcel_status.dart';
import '../local/parcel_dao.dart' show duplicateTrackCode;
import 'cargo_cloud.dart';

/// Firebase Auth + Firestore.
///
///   users/{uid}            name, phone, role
///   parcels/{трак код}     ачаа, төлөвийн түүх (history массив)
///
/// Трак код нь баримтын id тул давхардахгүй. Эрхийг firestore.rules шалгана.
class FirebaseCargoCloud implements CargoCloud {
  FirebaseCargoCloud(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  static const _timeout = Duration(seconds: 15);

  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _parcels => _db.collection('parcels');

  /// Firebase Auth и-мэйл шаарддаг тул утаснаас дотоод хаяг үүсгэнэ.
  /// Энэ хаяг руу захидал илгээхгүй.
  static String emailFor(String phone) => '$phone@cargo-app.mn';

  @override
  Future<AppUser> register({required String name, required String phone, required String password}) =>
      _guard(() async {
        final cred = await _auth.createUserWithEmailAndPassword(
            email: emailFor(phone), password: password);
        // Доорх бичилт тасалдвал login() энэ нэрээр профайлыг нөхөж үүсгэнэ.
        await cred.user!.updateDisplayName(name);
        return _createProfile(cred.user!.uid, name, phone);
      });

  @override
  Future<AppUser> login(String phone, String password) => _guard(() async {
        final cred =
            await _auth.signInWithEmailAndPassword(email: emailFor(phone), password: password);
        final user = cred.user!;
        final doc = await _users.doc(user.uid).get(const GetOptions(source: Source.server));
        if (doc.exists) return AppUser.fromMap({...doc.data()!, 'id': doc.id});
        return _createProfile(user.uid, user.displayName ?? phone, phone);
      });

  /// Аппаас үүссэн профайл үргэлж «user» ролетой — rules өөр ролийг хаана.
  Future<AppUser> _createProfile(String uid, String name, String phone) async {
    final user = AppUser(id: uid, name: name, phone: phone, role: UserRole.user);
    await _write((tx) => tx.set(_users.doc(uid), user.toMap()..remove('id')));
    return user;
  }

  @override
  Future<void> logout() => _auth.signOut();

  @override
  Future<({List<AppUser> users, List<Parcel> parcels})> fetch(AppUser actor) => _guard(() async {
        const server = GetOptions(source: Source.server);
        // Rules шүүлтүүр биш: хэрэглэгч ownerId-гаар шүүхгүй бол query бүхэлдээ татгалзагдана.
        final parcelDocs = actor.isAdmin
            ? await _parcels.get(server)
            : await _parcels.where('ownerId', isEqualTo: actor.id).get(server);
        final users = actor.isAdmin
            ? [
                for (final d in (await _users.get(server)).docs)
                  AppUser.fromMap({...d.data(), 'id': d.id}),
              ]
            : [actor];
        return (users: users, parcels: [for (final d in parcelDocs.docs) _fromDoc(d)]);
      });

  @override
  Future<void> createParcel(Parcel parcel) => _guard(
        () => _write((tx) => tx.set(_parcels.doc(parcel.trackCode), _toDoc(parcel))),
        // Байгаа баримт дээр set хийвэл «update» болж rules татгалзана = давхардсан код.
        onDenied: duplicateTrackCode,
      );

  @override
  Future<void> editParcel(Parcel parcel,
      {required String trackCode, required String description}) {
    final old = _parcels.doc(parcel.trackCode);
    if (trackCode == parcel.trackCode) {
      return _guard(() => _write((tx) => tx.update(old, {'description': description})));
    }
    // Баримтын id солигдох тул шинийг үүсгэж, хуучныг нэг transaction-д устгана.
    return _guard(
      () => _write((tx) => tx
        ..set(_parcels.doc(trackCode), {..._toDoc(parcel), 'description': description})
        ..delete(old)),
      onDenied: duplicateTrackCode,
    );
  }

  @override
  Future<void> deleteParcel(Parcel parcel) =>
      _guard(() => _write((tx) => tx.delete(_parcels.doc(parcel.trackCode))));

  @override
  Future<void> setWeight(Parcel parcel, {required double weightKg, required int price}) =>
      _guard(() => _write((tx) =>
          tx.update(_parcels.doc(parcel.trackCode), {'weightKg': weightKg, 'price': price})));

  /// Төлөв, түүх хоёр нэг баримтад тул хамт (atomic) бичигдэнэ.
  @override
  Future<void> setStatus(Parcel parcel, ParcelStatus status, DateTime at) =>
      _guard(() => _write((tx) => tx.update(_parcels.doc(parcel.trackCode), {
            'status': status.name,
            'history': [
              ...parcel.history.map(_eventToMap),
              _eventToMap(StatusEvent(status, at)),
            ],
          })));

  /// Энгийн set() офлайн үед дараалалд орж дараа нь гэнэт бичигддэг. Transaction
  /// офлайн үед шууд алдаа өгдөг тул локал, үүлэн сан зөрөхгүй.
  Future<void> _write(void Function(Transaction tx) action) =>
      _db.runTransaction((tx) async => action(tx), timeout: _timeout, maxAttempts: 2);

  static Map<String, Object?> _eventToMap(StatusEvent e) =>
      {'status': e.status.name, 'at': e.at.millisecondsSinceEpoch};

  static Map<String, Object?> _toDoc(Parcel p) => {
        'description': p.description,
        'ownerId': p.ownerId,
        'status': p.status.name,
        'weightKg': p.weightKg,
        'price': p.price,
        'createdAt': p.createdAt.millisecondsSinceEpoch,
        'history': p.history.map(_eventToMap).toList(),
      };

  static Parcel _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return Parcel(
      id: 0,
      trackCode: doc.id,
      description: data['description'] as String,
      ownerId: data['ownerId'] as String,
      status: ParcelStatus.values.byName(data['status'] as String),
      weightKg: (data['weightKg'] as num?)?.toDouble(),
      price: (data['price'] as num?)?.toInt(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(data['createdAt'] as int),
      history: [
        for (final e in (data['history'] as List).cast<Map<String, dynamic>>())
          StatusEvent(
            ParcelStatus.values.byName(e['status'] as String),
            DateTime.fromMillisecondsSinceEpoch(e['at'] as int),
          ),
      ],
    );
  }

  /// Firebase-ийн алдааг [AppException] болгоно.
  Future<T> _guard<T>(Future<T> Function() action, {AppException? onDenied}) async {
    try {
      return await action().timeout(_timeout);
    } on TimeoutException {
      throw const OfflineException();
    } on FirebaseException catch (e) {
      throw switch (e.code) {
        'network-request-failed' || 'unavailable' || 'deadline-exceeded' => const OfflineException(),
        'email-already-in-use' => const AppException('Энэ утас бүртгэлтэй байна'),
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' =>
          const AppException('Утас эсвэл нууц үг буруу'),
        'too-many-requests' => const AppException('Хэт олон оролдлого. Түр хүлээнэ үү'),
        'unauthenticated' => const AppException('Дахин нэвтэрнэ үү'),
        'permission-denied' || 'not-found' when _auth.currentUser == null =>
          const AppException('Дахин нэвтэрнэ үү'),
        'permission-denied' ||
        'not-found' =>
          onDenied ?? const AppException('Үйлдэл зөвшөөрөгдсөнгүй. Жагсаалтаа шинэчилнэ үү'),
        _ => AppException('Серверийн алдаа (${e.code})'),
      };
    }
  }
}
