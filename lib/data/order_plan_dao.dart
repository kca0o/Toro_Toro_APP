import 'package:sqflite/sqflite.dart';

import '../models/order_plan.dart';
import '../models/order_plan_item.dart';
import '../models/order_plan_summary.dart';
import '../utils/dates.dart';
import 'database_helper.dart';

class OrderPlanDao {
  OrderPlanDao({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  Future<Database> get _db => _helper.database;

  Future<OrderPlan?> getByDate(DateTime date) =>
      _getOne('plan_date = ?', [toDbDate(date)]);

  Future<OrderPlan?> getById(int id) => _getOne('id = ?', [id]);

  Future<OrderPlan?> _getOne(String where, List<Object?> whereArgs) async {
    final db = await _db;
    final plans = await db.query(
      'order_plans',
      where: where,
      whereArgs: whereArgs,
      limit: 1,
    );
    if (plans.isEmpty) return null;

    final planRow = plans.first;
    final itemRows = await db.query(
      'order_plan_items',
      where: 'plan_id = ?',
      whereArgs: [planRow['id']],
      orderBy: 'id',
    );
    return OrderPlan.fromMap(
      planRow,
      items: itemRows.map(OrderPlanItem.fromMap).toList(),
    );
  }

  // LEFT JOIN keeps plans with no items; yyyy-MM-dd dates sort correctly as text.
  Future<List<OrderPlanSummary>> getAllSummaries() async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT p.id,
             p.plan_date,
             p.target_cost_cents,
             COUNT(i.id)                  AS item_count,
             COALESCE(SUM(i.cost_cents), 0) AS total_cents
      FROM order_plans p
      LEFT JOIN order_plan_items i ON i.plan_id = p.id
      GROUP BY p.id
      ORDER BY p.plan_date DESC
    ''');
    return rows.map(OrderPlanSummary.fromMap).toList();
  }

  // Throws a DatabaseException if the date already has a plan (UNIQUE).
  Future<int> insert(OrderPlan plan) async {
    final db = await _db;
    // The plan and its items are saved together or not at all.
    return db.transaction((txn) async {
      final planId = await txn.insert(
        'order_plans',
        plan.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      for (final item in plan.items) {
        final row = item.toMap()
          ..remove('id')
          ..['plan_id'] = planId;
        await txn.insert('order_plan_items', row);
      }
      return planId;
    });
  }

  // Replaces the plan's items by deleting and re-inserting them, all in one transaction.
  Future<void> update(OrderPlan plan) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.update(
        'order_plans',
        plan.toMap()..remove('id'),
        where: 'id = ?',
        whereArgs: [plan.id],
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      await txn.delete('order_plan_items', where: 'plan_id = ?', whereArgs: [plan.id]);
      for (final item in plan.items) {
        final row = item.toMap()
          ..remove('id')
          ..['plan_id'] = plan.id;
        await txn.insert('order_plan_items', row);
      }
    });
  }

  // The plan's items are removed by ON DELETE CASCADE.
  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete('order_plans', where: 'id = ?', whereArgs: [id]);
  }
}
