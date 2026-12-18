part of 'booking_bloc.dart';

sealed class BookingEvent {}

class BookingEventLoadList extends BookingEvent {}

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