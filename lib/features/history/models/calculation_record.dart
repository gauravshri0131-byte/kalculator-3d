/// Model representing an individual calculation history entry
class CalculationRecord {
  final String id;
  final String expression;
  final String result;
  final DateTime timestamp;

  const CalculationRecord({
    required this.id,
    required this.expression,
    required this.result,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'expression': expression,
        'result': result,
        'timestamp': timestamp.toIso8601String(),
      };

  factory CalculationRecord.fromJson(Map<String, dynamic> json) {
    return CalculationRecord(
      id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
      expression: json['expression'] as String? ?? '',
      result: json['result'] as String? ?? '0',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  /// Formatted relative timestamp for clean display
  String get formattedTime {
    final now = DateTime.now();
    final local = timestamp.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    if (now.year == local.year && now.month == local.month && now.day == local.day) {
      return 'Today $hour:$minute';
    }

    final yesterday = now.subtract(const Duration(days: 1));
    if (yesterday.year == local.year && yesterday.month == local.month && yesterday.day == local.day) {
      return 'Yesterday $hour:$minute';
    }

    final day = local.day.toString().padLeft(2, '0');
    final monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final month = monthNames[local.month - 1];
    return '$day $month $hour:$minute';
  }
}
