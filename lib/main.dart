import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'data/auth_repository.dart';
import 'data/firebase/cargo_cloud.dart';
import 'data/firebase/firebase_cargo_cloud.dart';
import 'data/local/app_database.dart';
import 'data/local/parcel_dao.dart';
import 'data/local/session_storage.dart';
import 'data/local/user_dao.dart';
import 'data/parcel_repository.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await openAppDatabase();
  final cloud = await _openCloud();

  final auth = AuthProvider(AuthRepository(UserDao(db), SecureSessionStorage(), cloud: cloud));
  // runApp-аас өмнө сэргээснээр нэвтэрсэн хүнд login дэлгэц анивчихгүй.
  await auth.restore();
  runApp(CargoApp(auth: auth, parcels: ParcelRepository(ParcelDao(db), cloud: cloud)));
}

/// Firebase тохируулаагүй бол null — апп зөвхөн SQLite дээр ажиллана.
Future<CargoCloud?> _openCloud() async {
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    return FirebaseCargoCloud(FirebaseAuth.instance, FirebaseFirestore.instance);
  } catch (e) {
    debugPrint('Firebase идэвхгүй: $e');
    return null;
  }
}
