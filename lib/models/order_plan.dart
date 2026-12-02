import '../utils/dates.dart';
import 'order_plan_item.dart';

class OrderPlan {
  final int? id;

  final DateTime date;
  final int targetCostCents;
  final List<OrderPlanItem> items;
  final DateTime createdAt;

  const OrderPlan({
    this.id,
    required this.date,
    required this.targetCostCents,
    required this.items,
    required this.createdAt,
  });

  int get totalCents => items.fold(0, (sum, item) => sum + item.costCents);

  int get remainingCents => targetCostCents - totalCents;

  // Items live in another table, so the DAO loads them and passes them in.
  factory OrderPlan.fromMap(
    Map<String, Object?> map, {
    List<OrderPlanItem> items = const [],
  }) =>
      OrderPlan(
        id: map['id'] as int?,
        date: DateTime.parse(map['plan_date'] as String),
        targetCostCents: map['target_cost_cents'] as int,
        items: items,
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'plan_date': toDbDate(date),
        'target_cost_cents': targetCostCents,
        'created_at': createdAt.toIso8601String(),
      };
}
