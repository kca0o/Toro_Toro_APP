import 'food_item.dart';

class OrderPlanItem {
  final int? id;
  final int? planId;

  // Null once the menu item is deleted (ON DELETE SET NULL).
  final int? foodItemId;
  final String itemName;
  final int costCents;

  const OrderPlanItem({
    this.id,
    this.planId,
    this.foodItemId,
    required this.itemName,
    required this.costCents,
  });

  factory OrderPlanItem.fromFoodItem(FoodItem item) => OrderPlanItem(
        foodItemId: item.id,
        itemName: item.name,
        costCents: item.costCents,
      );

  factory OrderPlanItem.fromMap(Map<String, Object?> map) => OrderPlanItem(
        id: map['id'] as int?,
        planId: map['plan_id'] as int?,
        foodItemId: map['food_item_id'] as int?,
        itemName: map['item_name'] as String,
        costCents: map['cost_cents'] as int,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'plan_id': planId,
        'food_item_id': foodItemId,
        'item_name': itemName,
        'cost_cents': costCents,
      };
}
