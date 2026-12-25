import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/password_hasher.dart';

/// Туршилтын админ (README-д бичсэн). Сан анх үүсэхэд нэмэгдэнэ.
const seedAdminPhone = '99999999';
const seedAdminPassword = 'admin123';

/// SQLite сан нээнэ. Тестэд [factory]-д databaseFactoryFfi, [path]-д
/// inMemoryDatabasePath өгнө.
Future<Database> openAppDatabase({
  DatabaseFactory? factory,
  String? path,
  PasswordHasher hasher = const PasswordHasher(),
}) async {
  final f = factory ?? databaseFactory;
  final dbPath = path ?? p.join(await f.getDatabasesPath(), 'cargo.db');
  return f.openDatabase(
    dbPath,
    options: OpenDatabaseOptions(
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        // password_hash null = өөр төхөөрөмж дээр бүртгүүлсэн, зөвхөн нэр, утас нь татагдсан.
        await db.execute('''
          CREATE TABLE users(
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            phone TEXT NOT NULL UNIQUE,
            role TEXT NOT NULL CHECK(role IN ('user', 'admin')),
            password_hash TEXT,
            password_salt TEXT
          )''');
        await db.execute('''
          CREATE TABLE parcels(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            track_code TEXT NOT NULL UNIQUE,
            description TEXT NOT NULL,
            owner_id TEXT NOT NULL REFERENCES users(id) ON UPDATE CASCADE ON DELETE CASCADE,
            status TEXT NOT NULL,
            weight_kg REAL CHECK(weight_kg > 0 AND weight_kg <= 1000),
            price INTEGER,
            created_at INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE status_history(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            parcel_id INTEGER NOT NULL REFERENCES parcels(id) ON DELETE CASCADE,
            status TEXT NOT NULL,
            changed_at INTEGER NOT NULL,
            UNIQUE(parcel_id, status)
          )''');
        await db.execute('CREATE INDEX idx_parcels_owner ON parcels(owner_id)');

        final salt = hasher.newSalt();
        await db.insert('users', {
          'id': 'seed-admin',
          'name': 'Админ',
          'phone': seedAdminPhone,
          'role': 'admin',
          'password_hash': hasher.hash(seedAdminPassword, salt),
          'password_salt': salt,
        });
      },
    ),
  );
}
