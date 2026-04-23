class EmployeeRequestSummary {
  const EmployeeRequestSummary({
    required this.id,
    required this.type,
    required this.typeDisplay,
    required this.status,
    required this.statusDisplay,
    required this.title,
    required this.description,
    required this.amount,
    required this.createdAt,
    required this.source,
  });

  final String id;
  final String type;
  final String typeDisplay;
  final String status;
  final String statusDisplay;
  final String title;
  final String? description;
  final double? amount;
  final DateTime createdAt;
  final String source;

  factory EmployeeRequestSummary.fromJson(Map<String, dynamic> json) {
    final createdText = (json['created_at'] ?? '').toString().trim();
    final parsedDate = DateTime.tryParse(createdText) ?? DateTime.now();

    final amountRaw = json['amount'];
    double? amount;
    if (amountRaw is num) {
      amount = amountRaw.toDouble();
    } else if (amountRaw != null) {
      amount = double.tryParse(amountRaw.toString());
    }

    return EmployeeRequestSummary(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? '').toString().toUpperCase(),
      typeDisplay: (json['type_display'] ?? '').toString().trim(),
      status: (json['status'] ?? '').toString().toUpperCase(),
      statusDisplay: (json['status_display'] ?? '').toString().trim(),
      title: (json['title'] ?? '').toString().trim(),
      description: _nullableText(json['description']),
      amount: amount,
      createdAt: parsedDate,
      source: (json['source'] ?? 'employee_request').toString(),
    );
  }

  static String? _nullableText(Object? value) {
    final text = (value ?? '').toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') {
      return null;
    }
    return text;
  }
}
