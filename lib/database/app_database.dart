import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../config/app_config.dart';
import '../constants/app_constants.dart';

class AppDatabase {
  Database? _db;

  Database get db {
    final database = _db;
    if (database == null) throw StateError('Database is not open');
    return database;
  }

  Future<void> open() async {
    if (_db != null) return;
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, AppConfig.databaseName);
    _db = await openDatabase(
      path,
      version: AppConfig.databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
        await db.execute('PRAGMA journal_mode = WAL');
      },
      onCreate: (db, version) async {
        await _createSchema(db);
        await _seed(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute('PRAGMA user_version = $newVersion');
      },
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
CREATE TABLE categories(
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 name TEXT NOT NULL UNIQUE COLLATE NOCASE,
 display_order INTEGER NOT NULL DEFAULT 0,
 is_active INTEGER NOT NULL DEFAULT 1,
 created_at INTEGER NOT NULL,
 updated_at INTEGER NOT NULL
)''');
    await db.execute('''
CREATE TABLE products(
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 name TEXT NOT NULL COLLATE NOCASE,
 category_id INTEGER NOT NULL REFERENCES categories(id),
 category_name TEXT NOT NULL,
 price_per_kg REAL NOT NULL CHECK(price_per_kg >= 0),
 price_per_piece REAL CHECK(price_per_piece IS NULL OR price_per_piece >= 0),
 image_path TEXT,
 is_active INTEGER NOT NULL DEFAULT 1,
 is_favorite INTEGER NOT NULL DEFAULT 0,
 is_archived INTEGER NOT NULL DEFAULT 0,
 stock_quantity REAL NOT NULL DEFAULT 0,
 display_order INTEGER NOT NULL DEFAULT 0,
 search_keywords TEXT NOT NULL DEFAULT '',
 created_at INTEGER NOT NULL,
 updated_at INTEGER NOT NULL,
 UNIQUE(name, category_id)
)''');
    await db.execute('''
CREATE TABLE customers(
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 name TEXT NOT NULL DEFAULT '',
 phone TEXT NOT NULL DEFAULT '',
 address TEXT NOT NULL DEFAULT '',
 notes TEXT NOT NULL DEFAULT '',
 total_spending REAL NOT NULL DEFAULT 0,
 invoice_count INTEGER NOT NULL DEFAULT 0,
 last_purchase_at INTEGER,
 created_at INTEGER NOT NULL,
 updated_at INTEGER NOT NULL,
 UNIQUE(phone) ON CONFLICT IGNORE
)''');
    await db.execute('''
CREATE TABLE invoices(
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 invoice_number TEXT NOT NULL UNIQUE COLLATE NOCASE,
 customer_id INTEGER REFERENCES customers(id),
 customer_name TEXT NOT NULL DEFAULT '',
 customer_phone TEXT NOT NULL DEFAULT '',
 created_at INTEGER NOT NULL,
 subtotal REAL NOT NULL,
 item_discount_total REAL NOT NULL,
 flat_discount REAL NOT NULL,
 grand_total REAL NOT NULL,
 item_count INTEGER NOT NULL,
 note TEXT NOT NULL DEFAULT ''
)''');
    await db.execute('''
CREATE TABLE invoice_items(
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 invoice_id INTEGER NOT NULL REFERENCES invoices(id) ON DELETE CASCADE,
 product_id INTEGER NOT NULL,
 product_name TEXT NOT NULL,
 category_name TEXT NOT NULL DEFAULT '',
 quantity INTEGER NOT NULL CHECK(quantity > 0),
 unit TEXT NOT NULL DEFAULT 'gram',
 rate REAL NOT NULL CHECK(rate >= 0),
 gross_amount REAL NOT NULL,
 discount REAL NOT NULL DEFAULT 0 CHECK(discount >= 0),
 net_amount REAL NOT NULL
)''');
    await db.execute('''
CREATE TABLE settings(
 id INTEGER PRIMARY KEY CHECK(id = 1),
 shop_name TEXT NOT NULL,
 owner_name TEXT NOT NULL DEFAULT '',
 phone TEXT NOT NULL DEFAULT '',
 whatsapp TEXT NOT NULL DEFAULT '',
 address TEXT NOT NULL DEFAULT '',
 currency TEXT NOT NULL,
 invoice_prefix TEXT NOT NULL,
 next_invoice_number INTEGER NOT NULL CHECK(next_invoice_number > 0),
 theme_mode TEXT NOT NULL,
 language_code TEXT NOT NULL,
 footer_message TEXT NOT NULL,
 thank_you_message TEXT NOT NULL,
 confirm_before_delete INTEGER NOT NULL DEFAULT 1
)''');
    await db.execute('''
CREATE TABLE app_events(
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 event_type TEXT NOT NULL,
 entity_type TEXT NOT NULL,
 entity_id INTEGER,
 payload TEXT NOT NULL DEFAULT '',
 created_at INTEGER NOT NULL
)''');
    await db.execute('CREATE INDEX idx_products_search ON products(name, search_keywords, is_active, is_archived)');
    await db.execute('CREATE INDEX idx_invoices_created ON invoices(created_at DESC)');
    await db.execute('CREATE INDEX idx_invoice_search ON invoices(invoice_number, customer_name, customer_phone)');
    await db.execute('CREATE INDEX idx_items_product ON invoice_items(product_name, product_id)');
  }

  Future<void> _seed(Database db) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final categoryIds = <String, int>{};
    for (var i = 0; i < AppConstants.defaultCategories.length; i++) {
      final id = await db.insert('categories', {
        'name': AppConstants.defaultCategories[i],
        'display_order': i,
        'is_active': 1,
        'created_at': now,
        'updated_at': now,
      });
      categoryIds[AppConstants.defaultCategories[i]] = id;
    }
    await db.insert('settings', {
      'id': 1,
      'shop_name': AppConfig.appName,
      'owner_name': '',
      'phone': '',
      'whatsapp': '',
      'address': '',
      'currency': AppConfig.currency,
      'invoice_prefix': AppConfig.defaultInvoicePrefix,
      'next_invoice_number': 1,
      'theme_mode': 'system',
      'language_code': 'en',
      'footer_message': 'Fresh products, fair prices.',
      'thank_you_message': 'Thank you for shopping with us!',
      'confirm_before_delete': 1,
    });
    final products = [
      ('Potato', 'Vegetables', 120.0, true),
      ('Tomato', 'Vegetables', 180.0, true),
      ('Onion', 'Vegetables', 140.0, true),
      ('Green Chili', 'Vegetables', 260.0, false),
      ('Coriander', 'Vegetables', 240.0, false),
      ('Apple', 'Fruits', 420.0, true),
      ('Banana', 'Fruits', 220.0, true),
      ('Orange', 'Fruits', 280.0, false),
      ('Mango', 'Fruits', 360.0, true),
      ('Lemon', 'Fruits', 300.0, false),
    ];
    for (var i = 0; i < products.length; i++) {
      final product = products[i];
      await db.insert('products', {
        'name': product.$1,
        'category_id': categoryIds[product.$2],
        'category_name': product.$2,
        'price_per_kg': product.$3,
        'price_per_piece': null,
        'image_path': null,
        'is_active': 1,
        'is_favorite': product.$4 ? 1 : 0,
        'is_archived': 0,
        'stock_quantity': 0,
        'display_order': i,
        'search_keywords': product.$1.toLowerCase(),
        'created_at': now,
        'updated_at': now,
      });
    }
  }
}
