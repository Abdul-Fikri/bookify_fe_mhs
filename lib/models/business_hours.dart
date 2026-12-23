class BusinessHours {
  const BusinessHours({
    required this.id,
    required this.businessId,
    required this.dayOfWeek,
    required this.isClosed,
    required this.openTime,
    required this.closeTime,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int businessId;
  final int dayOfWeek;
  final bool isClosed;
  final String openTime;
  final String closeTime;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory BusinessHours.fromJson(Map<String, dynamic> json) {
    return BusinessHours(
      id: (json['id'] as num).toInt(),
      businessId: (json['business_id'] as num).toInt(),
      dayOfWeek: (json['day_of_week'] as num).toInt(),
      isClosed: json['is_closed'] == true || json['is_closed'] == 1,
      openTime: json['open_time']?.toString() ?? '09:00',
      closeTime: json['close_time']?.toString() ?? '17:00',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  BusinessHours copyWith({
    bool? isClosed,
    String? openTime,
    String? closeTime,
  }) {
    return BusinessHours(
      id: id,
      businessId: businessId,
      dayOfWeek: dayOfWeek,
      isClosed: isClosed ?? this.isClosed,
      openTime: openTime ?? this.openTime,
      closeTime: closeTime ?? this.closeTime,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'day_of_week': dayOfWeek,
      'is_closed': isClosed,
      'open_time': openTime,
      'close_time': closeTime,
    };
  }
}
