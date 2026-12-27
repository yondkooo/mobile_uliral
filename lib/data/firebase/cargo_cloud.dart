import '../../models/app_user.dart';
import '../../models/parcel.dart';
import '../../models/parcel_status.dart';

/// Үүлэн талын интерфейс. Repository-ууд Firebase-ийг шууд мэдэхгүй тул
/// тестэд хуурамч хэрэгжүүлэлт өгч, эсвэл null (зөвхөн SQLite) байж болно.
abstract interface class CargoCloud {
  Future<AppUser> register({required String name, required String phone, required String password});
  Future<AppUser> login(String phone, String password);
  Future<void> logout();

  /// Админд бүх хэрэглэгч, ачаа; хэрэглэгчид зөвхөн өөрийнх нь.
  Future<({List<AppUser> users, List<Parcel> parcels})> fetch(AppUser actor);

  Future<void> createParcel(Parcel parcel);
  Future<void> editParcel(Parcel parcel, {required String trackCode, required String description});
  Future<void> deleteParcel(Parcel parcel);
  Future<void> setWeight(Parcel parcel, {required double weightKg, required int price});
  Future<void> setStatus(Parcel parcel, ParcelStatus status, DateTime at);
}
