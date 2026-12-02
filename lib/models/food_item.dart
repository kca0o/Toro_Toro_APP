/// One menu item. Prices are stored as whole cents to avoid floating-point
/// rounding errors.
class FoodItem {
  final int? id;
  final String name;
  final int costCents;
  final String category;

  const FoodItem({
    this.id,
    required this.name,
    required this.costCents,
    required this.category,
  });

  factory FoodItem.fromMap(Map<String, Object?> map) => FoodItem(
        id: map['id'] as int?,
        name: map['name'] as String,
        costCents: map['cost_cents'] as int,
        category: map['category'] as String,
      );

  /// Column map for sqflite. `id` is left out when null so SQLite assigns it.
  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'cost_cents': costCents,
        'category': category,
      };

  FoodItem copyWith({int? id, String? name, int? costCents, String? category}) =>
      FoodItem(
        id: id ?? this.id,
        name: name ?? this.name,
        costCents: costCents ?? this.costCents,
        category: category ?? this.category,
      );

  @override
  String toString() => 'FoodItem($id, $name, $costCents, $category)';
}
