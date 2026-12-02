import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import 'database_helper.dart';

// All SQL for the food_items table.
class FoodItemDao {
  FoodItemDao({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  Future<Database> get _db => _helper.database;

  // item grouped by category and  sorted by name.
  Future<List<FoodItem>> getAll() async {
    final db = await _db;
    final rows = await db.query('food_items', orderBy: 'category, name');
    return rows.map(FoodItem.fromMap).toList();
  }

  // Inserts a new item and returns its id.

  Future<int> insert(FoodItem item) async {
    final db = await _db;
    return db.insert(
      'food_items',
      item.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // Updates the row with the item's id and returns the number of rows changed.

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

  // Deletes the item. Saved plans keep their snapshot name and price because
  // order_plan_items.food_item_id is ON DELETE SET NULL.
  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete('food_items', where: 'id = ?', whereArgs: [id]);
  }
}
