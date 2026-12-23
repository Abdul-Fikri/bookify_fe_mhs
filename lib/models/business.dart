import 'package:bookify_fe_mhs/models/owner.dart';

class Business {
  const Business({
    required this.id,
    required this.ownerId,
    this.owner,
    required this.name,
    required this.slug,
    this.description,
    this.phone,
    this.email,
    this.address,
    this.city,
    required this.timezone,
    required this.confirmationMode,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int ownerId;
  final Owner? owner;
  final String name;
  final String slug;
  final String? description;
  final String? phone;
  final String? email;
  final String? address;
  final String? city;
  final String timezone;
  final String confirmationMode;
  final String status;
  final String createdAt;
  final String updatedAt;

  factory Business.fromJson(Map<String, dynamic> json) {
    return Business(
      id: (json['id'] as num).toInt(),
      ownerId: (json['owner_id'] as num).toInt(),
      owner: json['owner'] is Map<String, dynamic>
          ? Owner.fromJson(json['owner'] as Map<String, dynamic>)
          : null,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      address: json['address']?.toString(),
      city: json['city']?.toString(),
      timezone: json['timezone']?.toString() ?? 'Asia/Jakarta',
      confirmationMode: json['confirmation_mode']?.toString() ?? 'automatic',
      status: json['status']?.toString() ?? 'active',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'slug': slug,
      'description': description,
      'phone': phone,
      'email': email,
      'address': address,
      'city': city,
      'timezone': timezone,
      'confirmation_mode': confirmationMode,
    };
  }
}
