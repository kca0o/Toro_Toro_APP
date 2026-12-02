import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import 'database_helper.dart';

class FoodItemDao {
  FoodItemDao({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  Future<Database> get _db => _helper.database;

  Future<List<FoodItem>> getAll() async {
    final db = await _db;
    final rows = await db.query('food_items', orderBy: 'category, name');
    return rows.map(FoodItem.fromMap).toList();
  }

  // Throws a DatabaseException if the name is already taken (UNIQUE).
  Future<int> insert(FoodItem item) async {
    final db = await _db;
    return db.insert(
      'food_items',
      item.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> update(FoodItem item) async {
    final db = await _db;
    return db.update(
      'food_items',
      item.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [item.id],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // Saved plans keep their copy of the item (food_item_id is ON DELETE SET NULL).
  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete('food_items', where: 'id = ?', whereArgs: [id]);
  }
}
