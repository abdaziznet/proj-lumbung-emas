import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Owns the on-device SQLite database and its schema lifecycle.
class LocalAppDatabase {
  LocalAppDatabase({this.databasePath});

  static const databaseName = 'lumbungemas.db';
  static const databaseVersion = 2;

  final String? databasePath;
  Database? _database;

  Future<Database> get database async => _database ??= await _open();

  Future<Database> _open() async {
    final path = databasePath ?? p.join(await getDatabasesPath(), databaseName);
    return openDatabase(
      path,
      version: databaseVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createSchema,
      onUpgrade: _upgradeSchema,
    );
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        user_id TEXT NOT NULL,
        transaction_id TEXT NOT NULL,
        brand TEXT NOT NULL,
        metal_type TEXT NOT NULL,
        weight_gram REAL NOT NULL CHECK(weight_gram > 0),
        purchase_price_per_gram REAL NOT NULL CHECK(purchase_price_per_gram >= 0),
        total_purchase_value REAL NOT NULL CHECK(total_purchase_value >= 0),
        purchase_date INTEGER NOT NULL,
        notes TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0 CHECK(is_deleted IN (0, 1)),
        PRIMARY KEY (user_id, transaction_id)
      )
    ''');
    await db.execute('''
      CREATE INDEX idx_transactions_owner_date
      ON transactions(user_id, is_deleted, purchase_date DESC)
    ''');
    await db.execute('''
      CREATE TABLE daily_prices (
        user_id TEXT NOT NULL,
        price_id TEXT NOT NULL,
        brand TEXT NOT NULL,
        metal_type TEXT NOT NULL,
        buy_price REAL NOT NULL CHECK(buy_price >= 0),
        sell_price REAL NOT NULL CHECK(sell_price >= 0),
        price_date INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        updated_by TEXT,
        PRIMARY KEY (user_id, brand, metal_type)
      )
    ''');
    await db.execute('''
      CREATE TABLE portfolio_summaries (
        user_id TEXT PRIMARY KEY NOT NULL,
        total_assets_value REAL NOT NULL,
        total_invested REAL NOT NULL,
        total_profit_loss REAL NOT NULL,
        profit_loss_percentage REAL NOT NULL,
        gold_value REAL NOT NULL,
        silver_value REAL NOT NULL,
        total_transactions INTEGER NOT NULL,
        last_calculated INTEGER NOT NULL
      )
    ''');
  }

  Future<void> _upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Version 2 removes the obsolete one-time import marker.
    if (oldVersion < 2 && newVersion >= 2) {
      await db.execute('DROP TABLE IF EXISTS data_migrations');
    }
  }

  Future<void> deleteUserData(String userId) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(
        'transactions',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await txn.delete(
        'daily_prices',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await txn.delete(
        'portfolio_summaries',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
    });
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    await db?.close();
  }
}
