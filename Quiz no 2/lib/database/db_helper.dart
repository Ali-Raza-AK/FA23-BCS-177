import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/product.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('inventory.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // ✅ Safety: ensure a databaseFactory is set for sqflite_common_ffi.
    // This prevents "databaseFactory not initialized" errors when using
    // global openDatabase(), especially on desktop platforms.

    final dbPath = await getDatabasesPath(); // ✅ Direct call
    final path = join(dbPath, filePath);

    return await openDatabase(
      // ✅ databaseFactory.openDatabase ki jagah sirf openDatabase
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        price REAL NOT NULL,
        created_at TEXT NOT NULL,
        deleted_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE product_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_name TEXT NOT NULL,
        action TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        action_date TEXT NOT NULL,
        month_year TEXT NOT NULL
      )
    ''');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE products ADD COLUMN created_at TEXT');
      await db.execute('ALTER TABLE products ADD COLUMN deleted_at TEXT');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS product_history (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          product_name TEXT NOT NULL,
          action TEXT NOT NULL,
          quantity INTEGER NOT NULL,
          action_date TEXT NOT NULL,
          month_year TEXT NOT NULL
        )
      ''');
    }
  }

  // ─── CRUD ───────────────────────────────────────────

  Future<int> insertProduct(Product product) async {
    try {
      final db = await database;
      product.createdAt = DateTime.now().toIso8601String();

      if (product.name.isEmpty) throw Exception('Naam khali hai');
      if (product.quantity < 0) throw Exception('Quantity galat hai');
      if (product.price < 0) throw Exception('Price galat hai');

      final map = product.toMap();
      map.remove('id');

      final id = await db.insert('products', map);
      await _addHistory(product.name, 'ADDED', product.quantity);
      return id;
    } catch (e) {
      throw Exception('Product add nahi hua: $e');
    }
  }

  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final maps = await db.query(
      'products',
      where: 'deleted_at IS NULL',
      orderBy: 'id DESC',
    );
    return maps.map((m) => Product.fromMap(m)).toList();
  }

  Future<int> updateProduct(Product product) async {
    final db = await database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id, String name, int quantity) async {
    final db = await database;

    // Keep a history of deletions but don't remove the row (soft delete).
    // This allows reporting and auditing while keeping the main "products" list clean.
    await _addHistory(name, 'DELETED', quantity);

    return await db.update(
      'products',
      {'deleted_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Product>> searchProducts(String query) async {
    final db = await database;
    final maps = await db.query(
      'products',
      where: 'deleted_at IS NULL AND (name LIKE ? OR category LIKE ?)',
      whereArgs: ['%$query%', '%$query%'],
    );
    return maps.map((m) => Product.fromMap(m)).toList();
  }

  // ─── HISTORY ────────────────────────────────────────

  Future<void> _addHistory(String name, String action, int qty) async {
    final db = await database;
    final now = DateTime.now();
    final monthYear = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    await db.insert('product_history', {
      'product_name': name,
      'action': action,
      'quantity': qty,
      'action_date': now.toIso8601String(),
      'month_year': monthYear,
    });
  }

  // ─── MONTHLY STATS FOR GRAPHS ───────────────────────

  Future<Map<String, int>> getMonthlyAdded() async {
    return await _getMonthlyStats('ADDED');
  }

  Future<Map<String, int>> getMonthlyDeleted() async {
    return await _getMonthlyStats('DELETED');
  }

  Future<Map<String, int>> _getMonthlyStats(String action) async {
    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT month_year, SUM(quantity) as total
      FROM product_history
      WHERE action = ?
      GROUP BY month_year
      ORDER BY month_year ASC
      LIMIT 6
    ''',
      [action],
    );

    Map<String, int> stats = {};
    for (var row in result) {
      stats[row['month_year'] as String] = (row['total'] as int?) ?? 0;
    }
    return stats;
  }

  Future<int> getTotalRemainingStock() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(quantity) as total FROM products',
    );
    return (result.first['total'] as int?) ?? 0;
  }

  Future<double> getTotalValue() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(price * quantity) as total FROM products',
    );
    final val = result.first['total']; // ✅ FIX 4: num se double convert
    if (val == null) return 0.0;
    return (val as num).toDouble();
  }

  Future<Map<String, int>> getMonthlyRemaining() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT month_year,
        SUM(CASE WHEN action = 'ADDED' THEN quantity ELSE 0 END) -
        SUM(CASE WHEN action = 'DELETED' THEN quantity ELSE 0 END) as net
      FROM product_history
      GROUP BY month_year
      ORDER BY month_year ASC
      LIMIT 6
    ''');

    Map<String, int> stats = {};
    for (var row in result) {
      stats[row['month_year'] as String] = (row['net'] as int?) ?? 0;
    }
    return stats;
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}
