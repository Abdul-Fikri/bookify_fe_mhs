import 'package:intl/intl.dart';

class Booking {
  int? id;
  int? serviceId;
  DateTime? bookingDate;
  DateTime? startTime;
  String? customerNotes;
  DateTime? createdAt;
  DateTime? updatedAt;

  Booking({
    this.id,
    this.serviceId,
    this.bookingDate,
    this.startTime,
    this.customerNotes,
    this.createdAt,
    this.updatedAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
    id: num.tryParse('${json['id']}')?.toInt(),
    serviceId: num.tryParse('${json['service_id']}')?.toInt(),
    bookingDate: DateTime.tryParse(json['booking_date'] as String? ?? ''),
    startTime: DateTime.tryParse(json['start_time'] as String? ?? ''),
    customerNotes: json['customer_notes']?.toString(),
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