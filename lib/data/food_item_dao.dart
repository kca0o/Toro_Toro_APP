import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import 'database_helper.dart';

/// All SQL for the food_items table.
class FoodItemDao {
  FoodItemDao({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  Future<Database> get _db => _helper.database;

  /// Every menu item, grouped by category and then sorted by name.
  Future<List<FoodItem>> getAll() async {
    final db = await _db;
    final rows = await db.query('food_items', orderBy: 'category, name');
    return rows.map(FoodItem.fromMap).toList();
  }
}
