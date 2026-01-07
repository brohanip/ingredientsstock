class Ingredient {
  String name;
  int quantity;
  String unit;
  String category;
  int minimumStock;
  DateTime lastUpdated;

  Ingredient({
    required this.name,
    required this.quantity,
    required this.unit,
    this.category = 'Lainnya',
    this.minimumStock = 0,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  bool get isLowStock => minimumStock > 0 && quantity <= minimumStock;

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'category': category,
      'minimumStock': minimumStock,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  // Create from JSON
  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      name: json['name'] as String,
      quantity: json['quantity'] as int,
      unit: json['unit'] as String,
      category: json['category'] as String? ?? 'Lainnya',
      minimumStock: json['minimumStock'] as int? ?? 0,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'] as String)
          : DateTime.now(),
    );
  }
}

