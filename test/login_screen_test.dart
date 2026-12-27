import 'package:cargo_app/app.dart';
import 'package:cargo_app/core/password_hasher.dart';
import 'package:cargo_app/data/auth_repository.dart';
import 'package:cargo_app/data/local/app_database.dart';
import 'package:cargo_app/data/local/parcel_dao.dart';
import 'package:cargo_app/data/local/session_storage.dart';
import 'package:cargo_app/data/local/user_dao.dart';
import 'package:cargo_app/data/parcel_repository.dart';
import 'package:cargo_app/providers/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  testWidgets('нэвтрээгүй хүн /admin руу орвол login гарч, хоосон форм алдаа харуулна',
      (tester) async {
    sqfliteFfiInit();
    const hasher = PasswordHasher(iterations: 1);
    final db = (await tester.runAsync(() => openAppDatabase(
        factory: databaseFactoryFfiNoIsolate, path: inMemoryDatabasePath, hasher: hasher)))!;
    final auth = AuthProvider(AuthRepository(UserDao(db), MemorySessionStorage(), hasher: hasher));

    await tester.pumpWidget(CargoApp(
        auth: auth, parcels: ParcelRepository(ParcelDao(db)), initialLocation: '/admin'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-phone')), findsOneWidget);

    await tester.tap(find.text('Нэвтрэх'));
    await tester.pump();
    expect(find.text('Утасны дугаараа оруулна уу'), findsOneWidget);
    expect(find.text('Нууц үгээ оруулна уу'), findsOneWidget);

    await tester.runAsync(db.close);
  });
}
