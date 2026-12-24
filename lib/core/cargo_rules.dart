// Системийн дүрэм (даалгаврын 2, 4-р хэсэг). Flutter, SQL-ээс хамааралгүй
// цэвэр функцүүд тул шууд unit тестлэнэ. firestore.rules-д ижил дүрэм бий:
// тариф, хязгаар өөрчилбөл хоёуланг нь засна.

import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';

/// Оюутны код 23b1num0369 → сүүлийн цифр 9.
const studentLastDigit = 9;

/// 1 кг-ийн тариф: 2500 + 100 × 9 = 3400₮.
const tariffPerKg = 2500 + 100 * studentLastDigit;

const minPrice = 3000;
const maxWeightKg = 1000;

/// Жин × тариф, бүхэл төгрөгт дугуйлж, доод үнийг хэрэглэнэ.
/// Бутархайн алдаанаас сэргийлж жинг эхлээд бүхэл грамм болгоно.
int calculatePrice(double weightKg, {int tariff = tariffPerKg}) {
  final grams = (weightKg * 1000).round();
  final price = (grams * tariff / 1000).round();
  return price < minPrice ? minPrice : price;
}

// ---- Эрх: зөвшөөрвөл null, үгүй бол шалтгаан буцаана ----

bool canView(AppUser actor, Parcel parcel) => actor.isAdmin || parcel.ownerId == actor.id;

String? createError(AppUser actor) => actor.isAdmin ? 'Админ ачаа нэмэх эрхгүй' : null;

/// Засах, устгах: зөвхөн эзэн нь, зөвхөн «Бүртгүүлсэн» төлөвт.
String? modifyError(AppUser actor, Parcel parcel) {
  if (actor.isAdmin || parcel.ownerId != actor.id) return 'Зөвхөн ачааны эзэн засаж, устгана';
  if (parcel.status != ParcelStatus.registered) {
    return 'Зөвхөн «${ParcelStatus.registered.label}» төлөвт засаж, устгана';
  }
  return null;
}

/// Жин: зөвхөн админ, зөвхөн «Агуулахад ирсэн» төлөвт.
String? weighError(AppUser actor, Parcel parcel) {
  if (!actor.isAdmin) return 'Зөвхөн админ жин бүртгэнэ';
  if (parcel.status != ParcelStatus.arrived) {
    return 'Жинг зөвхөн «${ParcelStatus.arrived.label}» төлөвт бүртгэнэ';
  }
  return null;
}

/// Төлөв: зөвхөн админ, яг нэг алхам урагш, жингүй бол тээвэрлэхгүй.
String? transitionError(AppUser actor, Parcel parcel, ParcelStatus to) {
  if (!actor.isAdmin) return 'Зөвхөн админ төлөв солино';
  if (parcel.status.next != to) return 'Төлөвийг зөвхөн нэг алхам урагшлуулна';
  if (to == ParcelStatus.inTransit && parcel.weightKg == null) {
    return 'Эхлээд жинг бүртгэнэ үү';
  }
  return null;
}
