class StockTransaction {
  final String id;
  final String ingredientName;
  final String type; // 'masuk' or 'keluar'
  final int quantity;
  final String unit;
  final DateTime date;
  final String? note;

  StockTransaction({
    required this.id,
    required this.ingredientName,
    required this.type,
    required this.quantity,
    required this.unit,
    required this.date,
    this.note,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ingredientName': ingredientName,
      'type': type,
      'quantity': quantity,
      'unit': unit,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  factory StockTransaction.fromJson(Map<String, dynamic> json) {
    return StockTransaction(
      id: json['id'] as String,
      ingredientName: json['ingredientName'] as String,
      type: json['type'] as String,
      quantity: json['quantity'] as int,
      unit: json['unit'] as String,
      date: DateTime.parse(json['date'] as String),
      note: json['note'] as String?,
    );
  }
}

