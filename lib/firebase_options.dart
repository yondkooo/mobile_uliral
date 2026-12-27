// Түр файл. `flutterfire configure` үүнийг бодит тохиргоогоор солино.
// Тохируулаагүй үед апп зөвхөн SQLite дээр ажиллана (main.dart).
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform =>
      throw UnsupportedError('Firebase тохируулаагүй байна');
}
