import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'seed_data.dart';

/// Opens the single app database and creates the schema on first launch.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'toro_toro.db';
  static const int _dbVersion = 1;

  Database? _database;

  /// Opens the database the first time it is needed, then reuses it.
  Future<Database> get database async => _database ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
    );
  }

  /// SQLite leaves foreign keys off by default, so CASCADE and SET NULL
  /// only work after this pragma runs on every connection.
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE food_items (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        name       TEXT    NOT NULL UNIQUE,
        cost_cents INTEGER NOT NULL CHECK (cost_cents > 0),
        category   TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE order_plans (
        id                INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_date         TEXT    NOT NULL UNIQUE,
        target_cost_cents INTEGER NOT NULL,
        created_at        TEXT    NOT NULL
      )
    ''');

    // item_name and cost_cents are snapshots, so a saved plan keeps its
    // original name and price even if the menu item is edited or deleted.
    await db.execute('''
      CREATE TABLE order_plan_items (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_id      INTEGER NOT NULL
                     REFERENCES order_plans(id) ON DELETE CASCADE,
        food_item_id INTEGER
                     REFERENCES food_items(id) ON DELETE SET NULL,
        item_name    TEXT    NOT NULL,
        cost_cents   INTEGER NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_order_plan_items_plan_id ON order_plan_items(plan_id)',
    );

    final batch = db.batch();
    for (final item in kSeedFoodItems) {
      batch.insert('food_items', item);
    }
    await batch.commit(noResult: true);
  }
}
