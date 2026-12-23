import 'package:intl/intl.dart';

class Booking {
  int? id;
  int? businessId;
  int? serviceId;
  String? serviceName;
  String? customerName;
  DateTime? bookingDate;
  DateTime? startTime;
  String? customerNotes;
  String? status;
  DateTime? createdAt;
  DateTime? updatedAt;

  Booking({
    this.id,
    this.businessId,
    this.serviceId,
    this.serviceName,
    this.customerName,
    this.bookingDate,
    this.startTime,
    this.customerNotes,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  bool get canCancel {
    final s = (status ?? '').trim().toLowerCase();
    return id != null &&
        s != 'cancelled' &&
        s != 'canceled' &&
        s != 'completed' &&
        s != 'rejected' &&
        s != 'no_show' &&
        s != 'no-show';
  }

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
    id: num.tryParse('${json['id']}')?.toInt(),
    businessId: num.tryParse('${json['business_id']}')?.toInt(),
    serviceId: num.tryParse('${json['service_id']}')?.toInt(),
    serviceName: json['service_name']?.toString() ??
        (json['service'] is Map ? json['service']['name']?.toString() : null),
    customerName: json['customer_name']?.toString() ??
        (json['customer'] is Map
            ? json['customer']['name']?.toString()
            : json['user'] is Map
                ? json['user']['name']?.toString()
                : null),
    bookingDate: DateTime.tryParse(json['booking_date'] as String? ?? ''),
    startTime: DateTime.tryParse(json['start_time'] as String? ?? ''),
    customerNotes: json['customer_notes']?.toString(),
    status: json['status']?.toString(),
    createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
  );

  Map<String, dynamic> toJson() => {
    'service_id': serviceId,
    'booking_date': bookingDate == null
        ? null
        : DateFormat('yyyy-MM-dd').format(bookingDate!),
    'start_time': startTime?.toUtc().toIso8601String(),
    'customer_notes': customerNotes,
  };
}