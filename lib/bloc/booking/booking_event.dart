part of 'booking_bloc.dart';

sealed class BookingEvent {}

class BookingEventLoadList extends BookingEvent {}

class BookingEventLoadDetail extends BookingEvent {
  final int id;
  BookingEventLoadDetail(this.id);
}

class BookingEventSave extends BookingEvent {
  final Booking booking;
  BookingEventSave(this.booking);
}

class BookingEventCancel extends BookingEvent {
  final int id;
  BookingEventCancel(this.id);
}

class BookingEventUpdate extends BookingEvent {
  final Booking booking;
  BookingEventUpdate(this.booking);
}

class BookingEventLoadBusinessList extends BookingEvent {
  final int businessId;
  BookingEventLoadBusinessList(this.businessId);
}

class BookingEventLoadBusinessDetail extends BookingEvent {
  final int businessId;
  final int bookingId;
  BookingEventLoadBusinessDetail({
    required this.businessId,
    required this.bookingId,
  });
}

class BookingEventReject extends BookingEvent {
  final int businessId;
  final int bookingId;
  BookingEventReject({required this.businessId, required this.bookingId});
}

class BookingEventConfirm extends BookingEvent {
  final int businessId;
  final int bookingId;
  BookingEventConfirm({required this.businessId, required this.bookingId});
}

class BookingEventComplete extends BookingEvent {
  final int businessId;
  final int bookingId;
  BookingEventComplete({required this.businessId, required this.bookingId});
}

class BookingEventNoShow extends BookingEvent {
  final int businessId;
  final int bookingId;
  BookingEventNoShow({required this.businessId, required this.bookingId});
}

class BookingEventOwnerCancel extends BookingEvent {
  final int businessId;
  final int bookingId;
  BookingEventOwnerCancel({required this.businessId, required this.bookingId});
}