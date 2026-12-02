// One History row; the count and total come from SQL (JOIN + GROUP BY).
class OrderPlanSummary {
  final int id;
  final DateTime date;
  final int targetCostCents;
  final int itemCount;
  final int totalCents;

  const OrderPlanSummary({
    required this.id,
    required this.date,
    required this.targetCostCents,
    required this.itemCount,
    required this.totalCents,
  });

  factory OrderPlanSummary.fromMap(Map<String, Object?> map) => OrderPlanSummary(
        id: map['id'] as int,
        date: DateTime.parse(map['plan_date'] as String),
        targetCostCents: map['target_cost_cents'] as int,
        itemCount: map['item_count'] as int,
        totalCents: map['total_cents'] as int,
      );
}
