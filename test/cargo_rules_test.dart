import 'package:cargo_app/core/cargo_rules.dart';
import 'package:cargo_app/core/router.dart';
import 'package:cargo_app/core/validators.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/parcel.dart';
import 'package:cargo_app/models/parcel_status.dart';
import 'package:flutter_test/flutter_test.dart';

const admin = AppUser(id: 'a', name: 'Админ', phone: '99999999', role: UserRole.admin);
const owner = AppUser(id: 'u1', name: 'Бат', phone: '88112233', role: UserRole.user);
const other = AppUser(id: 'u2', name: 'Сараа', phone: '88445566', role: UserRole.user);

Parcel parcel(ParcelStatus status, {double? weight}) => Parcel(
      id: 1,
      trackCode: 'AB12345678',
      description: 'Гутал',
      ownerId: owner.id,
      status: status,
      createdAt: DateTime(2026),
      weightKg: weight,
    );

void main() {
  group('Үнэ', () {
    test('даалгаврын жишээ (тариф 2500₮)', () {
      expect(calculatePrice(2.5, tariff: 2500), 6250);
      expect(calculatePrice(1.234, tariff: 2500), 3085);
      expect(calculatePrice(0.5, tariff: 2500), 3000);
    });

    test('миний тариф 3400₮, доод үнийн хил', () {
      expect(tariffPerKg, 3400);
      expect(calculatePrice(2.5), 8500);
      expect(calculatePrice(0.882), 3000); // 2998.8 → доод үнэ
      expect(calculatePrice(0.883), 3002);
    });

    test('хагас төгрөгийг дээш дугуйлна', () {
      expect(calculatePrice(1.201, tariff: 2500), 3003); // 3002.5
    });
  });

  group('Төлөвийн дүрэм', () {
    test('зөвхөн нэг алхам урагш: алгасах, буцаах, давтах боломжгүй', () {
      for (final from in ParcelStatus.values) {
        for (final to in ParcelStatus.values) {
          final error = transitionError(admin, parcel(from, weight: 1), to);
          expect(error == null, to.index == from.index + 1, reason: '$from → $to');
        }
      }
    });

    test('жингүй ачааг тээвэрлэж болохгүй', () {
      expect(transitionError(admin, parcel(ParcelStatus.arrived), ParcelStatus.inTransit),
          isNotNull);
    });

    test('жинг зөвхөн «Агуулахад ирсэн» төлөвт бүртгэнэ', () {
      for (final s in ParcelStatus.values) {
        expect(weighError(admin, parcel(s)) == null, s == ParcelStatus.arrived);
      }
    });
  });

  group('Эрх', () {
    test('хэрэглэгч жин, төлөв өөрчлөхгүй; админ ачаа нэмэхгүй', () {
      expect(weighError(owner, parcel(ParcelStatus.arrived)), isNotNull);
      expect(transitionError(owner, parcel(ParcelStatus.registered), ParcelStatus.arrived),
          isNotNull);
      expect(createError(admin), isNotNull);
      expect(createError(owner), isNull);
    });

    test('засах, устгах: зөвхөн эзэн, зөвхөн «Бүртгүүлсэн»', () {
      expect(modifyError(owner, parcel(ParcelStatus.registered)), isNull);
      expect(modifyError(owner, parcel(ParcelStatus.arrived)), isNotNull);
      expect(modifyError(other, parcel(ParcelStatus.registered)), isNotNull);
      expect(modifyError(admin, parcel(ParcelStatus.registered)), isNotNull);
    });

    test('router: роль бүр зөвхөн өөрийн замд', () {
      expect(guardRedirect(null, '/home'), '/login');
      expect(guardRedirect(null, '/register'), isNull);
      expect(guardRedirect(owner, '/admin'), '/home');
      expect(guardRedirect(owner, '/admin/parcel/1'), '/home');
      expect(guardRedirect(owner, '/home/parcel/1'), isNull);
      expect(guardRedirect(admin, '/home/new'), '/admin');
      expect(guardRedirect(admin, '/login'), '/admin');
    });
  });

  group('Validator', () {
    test('утас', () {
      expect(validatePhone('99112233'), isNull);
      for (final bad in ['', '59112233', '9911223', '991122334', '9911223a']) {
        expect(validatePhone(bad), isNotNull, reason: bad);
      }
    });

    test('нууц үг', () {
      expect(validatePassword('123456'), isNull);
      expect(validatePassword('12345'), isNotNull);
    });

    test('трак код', () {
      expect(validateTrackCode('ab123456'), isNull);
      expect(normalizeTrackCode(' ab123456 '), 'AB123456');
      for (final bad in ['AB12345', 'A' * 21, 'AB-12345', 'АБ123456']) {
        expect(validateTrackCode(bad), isNotNull, reason: bad);
      }
    });

    test('жин', () {
      expect(validateWeight('1000'), isNull);
      expect(parseWeight('2,5'), 2.5);
      for (final bad in ['', '0', '-1', '1000.001', 'abc', '1.2345']) {
        expect(validateWeight(bad), isNotNull, reason: bad);
      }
    });
  });
}
