class Layanan {
  const Layanan({
    required this.id,
    required this.businessId,
    required this.name,
    this.description,
    required this.durationMinutes,
    required this.price,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int businessId;
  final String name;
  final String? description;
  final int durationMinutes;
  final String price;
  final String status;
  final String createdAt;
  final String updatedAt;

  factory Layanan.fromJson(Map<String, dynamic> json) {
    return Layanan(
      id: (json['id'] as num).toInt(),
      businessId: (json['business_id'] as num).toInt(),
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      durationMinutes:
          (json['duration_minutes'] as num).toInt(),
      price: json['price']?.toString() ?? '0.00',
      status: json['status']?.toString() ?? 'active',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'business_id': businessId,
      'name': name,
      'description': description,
      'duration_minutes': durationMinutes,
      'price': price,
      'status': status,
    };
  }
}
