# Карго апп

Гадаадаас ирэх ачааг бүртгэж, явцыг хянах Flutter апп. Хоёр ролетой: **Хэрэглэгч**, **Админ**.

| | |
|---|---|
| Оюутны код | 23b1num0369 |
| Тариф | 2500 + 100 × 9 = **3400₮/кг**, доод үнэ 3000₮ |
| Туршилтын админ | утас `99999999`, нууц үг `admin123` |

## Ажиллуулах

```bash
flutter pub get
flutter run                  # Android
flutter analyze
flutter test
flutter build apk --release  # build/app/outputs/flutter-apk/app-release.apk
```

### Firebase

Апп `cargo-app-3b0ac7` төсөлд холбогдсон тул нэмэлт тохиргоо хэрэггүй.
Өөр Firebase төсөлд холбох бол:

1. Firebase төсөлд Authentication → **Email/Password**, мөн **Firestore Database** нээнэ.
2. `flutterfire configure --platforms=android`
3. `firebase deploy --only firestore:rules`
4. Админ: Authentication-д `99999999@cargo-app.mn` / `admin123` хэрэглэгч нэмж, Firestore-д
   `users/{uid}` баримтыг `name: "Админ"`, `phone: "99999999"`, `role: "admin"` талбартай үүсгэнэ.
   Security Rules өөр утсаар админ профайл үүсгэхийг хаадаг.

## Бүтэц

```
lib/
  core/        дүрэм, үнэ (cargo_rules), validator, router, hash, theme
  models/      AppUser, Parcel, ParcelStatus
  data/
    local/     SQLite: app_database, user_dao, parcel_dao, session_storage
    firebase/  CargoCloud интерфейс, Firebase хэрэгжүүлэлт
    auth_repository.dart, parcel_repository.dart
  providers/   дэлгэцийн төлөв (ChangeNotifier)
  screens/     login, register, home, parcel_*, admin_*
  widgets/     нийтлэг виджет
firestore.rules
```

Урсгал: **screen → provider → repository → DAO (SQLite) / CargoCloud (Firebase)**. SQL зөвхөн `data/local`-д бий.

- **Бичих:** дүрэм шалгах → Firestore → SQLite. Firestore унавал SQLite өөрчлөгдөхгүй.
- **Унших:** Firestore-оос татаж SQLite-д хадгалаад, дэлгэц SQLite-ээс уншина. Интернэтгүй үед сүүлд татсан мэдээлэл харагдана, харин өөрчлөлт хийх боломжгүй.
- **Хүснэгт:** `users` 1—n `parcels` 1—n `status_history` (foreign key). Төлөв ба түүх нэг transaction-д бичигдэнэ.
- **Нууц үг:** PBKDF2-HMAC-SHA256, хэрэглэгч бүр өөр salt-тай.
- **Эрх:** router-ийн redirect, repository, Firestore Security Rules гурван түвшинд шалгана.

## Нэмэлт сан

| Сан | Шалтгаан |
|---|---|
| `crypto` | Нууц үгийг hash хийх |
| `flutter_secure_storage` | Нэвтэрсэн хэрэглэгчийн id-г шифрлэж хадгалах |
| `path` | Өгөгдлийн сангийн файлын зам |
| `sqflite_common_ffi` (dev) | SQLite-ийг тестэд ажиллуулах |

## Дэлгэц

| Нэвтрэх | Хэрэглэгчийн нүүр | Дэлгэрэнгүй |
|---|---|---|
| ![](screenshots/1_login.png) | ![](screenshots/2_user_home.png) | ![](screenshots/3_user_detail.png) |

| Админы нүүр | Жин бүртгэх |
|---|---|
| ![](screenshots/4_admin_home.png) | ![](screenshots/5_admin_weight.png) |

## Ашигласан эх сурвалж

- **AI (Claude Code):** архитектур, аппын код, Security Rules, тест, README-г бичихэд ашигласан.
- Лаб 3–6 (ShopLite): router, Provider, DAO, Firebase-ийн бүтцийн загвар.

## Хийж амжаагүй

- Бодит цагийн шинэчлэл байхгүй: жагсаалтыг доош татаж шинэчилнэ.
- Нууц үг сэргээх, солих боломжгүй.
- Release APK debug түлхүүрээр гарын үсэг зурагдсан.
