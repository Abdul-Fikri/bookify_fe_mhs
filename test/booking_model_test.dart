import 'dart:convert';

import 'package:bookify_fe_mhs/models/booking.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Booking.toJson produces valid JSON with service_id and string dates', () {
    final date = DateTime(2026, 12, 18);
    final start = DateTime(2026, 12, 18, 10, 27);
    final booking = Booking(
      id: 1,
      serviceId: 11,
      bookingDate: date,
      startTime: start,
      customerNotes: 'hahaha',
    );

    final jsonMap = booking.toJson();

    expect(jsonMap.containsKey('servise_id'), isFalse);
    expect(jsonMap['service_id'], 11);
    expect(jsonMap['booking_date'], '2026-12-18');
    expect(jsonMap['start_time'], start.toUtc().toIso8601String());
    expect(jsonMap['customer_notes'], 'hahaha');
    expect(() => jsonEncode(jsonMap), returnsNormally);
  });

  test('Booking.fromJson parses response fields', () {
    final booking = Booking.fromJson({
      'id': 5,
      'service_id': 11,
      'booking_date': '2026-12-18',
      'start_time': '2026-12-18T03:27:00.000Z',
      'customer_notes': 'catatan',
      'created_at': '2026-12-18T03:34:15.464Z',
      'updated_at': '2026-12-18T03:34:15.464Z',
    });

    expect(booking.id, 5);
    expect(booking.serviceId, 11);
    expect(booking.bookingDate, DateTime(2026, 12, 18));
    expect(booking.startTime, DateTime.utc(2026, 12, 18, 3, 27));
    expect(booking.customerNotes, 'catatan');
    expect(booking.createdAt, DateTime.utc(2026, 12, 18, 3, 34, 15, 464));
    expect(booking.updatedAt, DateTime.utc(2026, 12, 18, 3, 34, 15, 464));
  });
}
