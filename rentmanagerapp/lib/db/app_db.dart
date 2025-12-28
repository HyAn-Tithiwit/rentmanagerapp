import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDb {
  static Database? _db;

  static const _dbName = "rent_manager.db";
  static const _version = 5;

  static Future<Database> instance() async {
    if (_db != null) return _db!;
    final path = join(await getDatabasesPath(), _dbName);

    _db = await openDatabase(
      path,
      version: _version,
      onConfigure: (db) async {
        await db.execute("PRAGMA foreign_keys = ON");
      },
      onCreate: (db, version) async {
        await _createV1(db);
        await _createV2(db);
        await _createV3(db);
        await _createV5(db);      // ✅ announcements
        await _createIndexes(db); // ✅ indexes
      },
      onUpgrade: (db, oldV, newV) async {
        // V2
        if (oldV < 2) {
          await _createV2(db);
        } else {
          // nếu tenants đã tồn tại nhưng thiếu user_id
          try {
            await db.execute("ALTER TABLE tenants ADD COLUMN user_id INTEGER");
          } catch (_) {}
        }

        // V3
        if (oldV < 3) {
          await _createV3(db);
        }

        // V5
        if (oldV < 5) {
          await _createV5(db);
        }

        // indexes (đảm bảo luôn có)
        await _createIndexes(db);
      },
    );

    return _db!;
  }

  // ===================== V1 =====================
  static Future<void> _createV1(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        role TEXT NOT NULL,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        pass_hash TEXT NOT NULL,
        created_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS areas(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        note TEXT,
        created_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS rooms(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        area_id INTEGER,
        name TEXT NOT NULL,
        price INTEGER NOT NULL,
        area_size REAL,
        status TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        FOREIGN KEY(area_id) REFERENCES areas(id) ON DELETE SET NULL
      );
    ''');
  }

  // ===================== V2 =====================
  static Future<void> _createV2(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS tenants(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        full_name TEXT NOT NULL,
        cccd TEXT,
        phone TEXT,
        note TEXT,
        created_at INTEGER NOT NULL,
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE SET NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS contracts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tenant_id INTEGER NOT NULL,
        room_id INTEGER NOT NULL,
        start_at INTEGER NOT NULL,
        end_at INTEGER,
        deposit INTEGER NOT NULL,
        rent_price INTEGER NOT NULL,
        is_active INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        FOREIGN KEY(tenant_id) REFERENCES tenants(id) ON DELETE CASCADE,
        FOREIGN KEY(room_id) REFERENCES rooms(id) ON DELETE CASCADE
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS bills(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        contract_id INTEGER NOT NULL,
        bill_month TEXT NOT NULL,
        room_fee INTEGER NOT NULL,
        electric INTEGER NOT NULL,
        water INTEGER NOT NULL,
        internet INTEGER NOT NULL,
        other INTEGER NOT NULL,
        total INTEGER NOT NULL,
        is_paid INTEGER NOT NULL,
        paid_at INTEGER,
        created_at INTEGER NOT NULL,
        FOREIGN KEY(contract_id) REFERENCES contracts(id) ON DELETE CASCADE
      );
    ''');
  }

  // ===================== V3 =====================
  static Future<void> _createV3(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS requests(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tenant_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        detail TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        FOREIGN KEY(tenant_id) REFERENCES tenants(id) ON DELETE CASCADE
      );
    ''');
  }

  // ===================== V5 =====================
  static Future<void> _createV5(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS announcements(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        created_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_announcements_created_at
      ON announcements(created_at);
    ''');
  }

  // ===================== INDEXES =====================
  static Future<void> _createIndexes(Database db) async {
    await db.execute('''
      CREATE UNIQUE INDEX IF NOT EXISTS idx_tenants_user_id_unique
      ON tenants(user_id)
      WHERE user_id IS NOT NULL;
    ''');

    await db.execute('''
      CREATE UNIQUE INDEX IF NOT EXISTS idx_bills_contract_month_unique
      ON bills(contract_id, bill_month);
    ''');

    await db.execute("CREATE INDEX IF NOT EXISTS idx_rooms_status ON rooms(status);");
    await db.execute("CREATE INDEX IF NOT EXISTS idx_bills_paid ON bills(is_paid);");
    await db.execute("CREATE INDEX IF NOT EXISTS idx_requests_status ON requests(status);");
    await db.execute("CREATE INDEX IF NOT EXISTS idx_contracts_active ON contracts(is_active);");
  }
}
