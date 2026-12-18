class Schedule {
  const Schedule({
    required this.id,
    required this.businessId,
    required this.date,
    required this.reason,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int businessId;
  final String date;
  final String reason;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: (json['id'] as num).toInt(),
      businessId: (json['business_id'] as num).toInt(),
      date: json['date']?.toString() ?? '',
      reason: json['reason']?.toString() ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {'business_id': businessId, 'date': date, 'reason': reason};
  }
}
