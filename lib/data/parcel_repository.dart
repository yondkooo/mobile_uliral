import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';
import '../core/cargo_rules.dart';
import '../core/validators.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import 'firebase/cargo_cloud.dart';
import 'local/parcel_dao.dart';

/// Ачааны бүх үйлдэл. Дараалал үргэлж ижил:
///   1. дүрэм, эрх шалгах (cargo_rules)  2. үүлэнд бичих  3. SQLite-д бичих
/// Үүлэн бичилт унавал локал сан өөрчлөгдөхгүй. Дэлгэц үргэлж SQLite-ээс уншина.
///
/// Өөрчлөлт бүрт notifyListeners() дуудагдаж жагсаалтууд дахин уншина.
class ParcelRepository extends ChangeNotifier {
  ParcelRepository(this._dao, {this.cloud, DateTime Function()? now}) : _now = now ?? DateTime.now;

  final ParcelDao _dao;
  final CargoCloud? cloud;
  final DateTime Function() _now;

  /// Үүлнээс татаж SQLite-ийг шинэчилнэ. Интернэтгүй бол false.
  Future<bool> sync(AppUser actor) async {
    final cloud = this.cloud;
    if (cloud == null) return true;
    try {
      final data = await cloud.fetch(actor);
      await _dao.replaceAll(data.users, data.parcels, ownerId: actor.isAdmin ? null : actor.id);
      return true;
    } on OfflineException {
      return false;
    }
  }

  Future<List<Parcel>> myParcels(AppUser actor) => _dao.byOwner(actor.id);

  Future<List<Parcel>> search(AppUser actor, {String query = '', ParcelStatus? status}) {
    _requireAdmin(actor);
    return _dao.search(query: query, status: status);
  }

  Future<Map<ParcelStatus, int>> countByStatus(AppUser actor) {
    _requireAdmin(actor);
    return _dao.countByStatus();
  }

  Future<Parcel> getById(AppUser actor, int id) async {
    final parcel = await _dao.findById(id);
    // Бусдын ачаа байгаа эсэхийг ч мэдэгдэхгүй.
    if (parcel == null || !canView(actor, parcel)) throw const AppException('Ачаа олдсонгүй');
    return parcel;
  }

  Future<void> create(AppUser actor,
      {required String trackCode, required String description}) async {
    _check(createError(actor));
    final code = _validCode(trackCode, description);
    if (await _dao.trackCodeExists(code)) throw duplicateTrackCode;
    final now = _now();
    final parcel = Parcel(
      id: 0,
      trackCode: code,
      description: description.trim(),
      ownerId: actor.id,
      status: ParcelStatus.registered,
      createdAt: now,
      history: [StatusEvent(ParcelStatus.registered, now)],
    );
    await cloud?.createParcel(parcel);
    await _dao.insert(parcel);
    notifyListeners();
  }

  Future<void> edit(AppUser actor, int id,
      {required String trackCode, required String description}) async {
    final parcel = await getById(actor, id);
    _check(modifyError(actor, parcel));
    final code = _validCode(trackCode, description);
    if (code != parcel.trackCode && await _dao.trackCodeExists(code)) throw duplicateTrackCode;
    await cloud?.editParcel(parcel, trackCode: code, description: description.trim());
    await _dao.updateDetails(id, trackCode: code, description: description.trim());
    notifyListeners();
  }

  Future<void> delete(AppUser actor, int id) async {
    final parcel = await getById(actor, id);
    _check(modifyError(actor, parcel));
    await cloud?.deleteParcel(parcel);
    await _dao.delete(id);
    notifyListeners();
  }

  Future<void> setWeight(AppUser actor, int id, double weightKg) async {
    final parcel = await getById(actor, id);
    _check(weighError(actor, parcel));
    _check(validateWeight(weightKg.toString()));
    final price = calculatePrice(weightKg);
    await cloud?.setWeight(parcel, weightKg: weightKg, price: price);
    await _dao.updateWeight(id, weightKg: weightKg, price: price);
    notifyListeners();
  }

  Future<void> changeStatus(AppUser actor, int id, ParcelStatus to) async {
    final parcel = await getById(actor, id);
    _check(transitionError(actor, parcel, to));
    final now = _now();
    await cloud?.setStatus(parcel, to, now);
    await _dao.updateStatus(id, from: parcel.status, event: StatusEvent(to, now));
    notifyListeners();
  }

  String _validCode(String trackCode, String description) {
    _check(validateTrackCode(trackCode));
    _check(validateDescription(description));
    return normalizeTrackCode(trackCode);
  }

  void _requireAdmin(AppUser actor) {
    if (!actor.isAdmin) throw const AppException('Зөвхөн админ бүх ачааг харна');
  }

  void _check(String? error) {
    if (error != null) throw AppException(error);
  }
}
