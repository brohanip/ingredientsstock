class ActivityLog {
  final String id;
  final String ingredientName;
  final String action; // 'added' or 'updated'
  final DateTime timestamp;
  final Map<String, dynamic>? details; // Additional info like old/new values

  ActivityLog({
    required this.id,
    required this.ingredientName,
    required this.action,
    required this.timestamp,
    this.details,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ingredientName': ingredientName,
      'action': action,
      'timestamp': timestamp.toIso8601String(),
      'details': details,
    };
  }

  factory ActivityLog.fromJson(Map<String, dynamic> json) {
    return ActivityLog(
      id: json['id'] as String,
      ingredientName: json['ingredientName'] as String,
      action: json['action'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      details: json['details'] as Map<String, dynamic>?,
    );
  }
}

