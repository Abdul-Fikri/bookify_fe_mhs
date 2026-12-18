part of 'booking_bloc.dart';

abstract class BookingState {}

class BookingStateInitial extends BookingState {}

class BookingStateLoading extends BookingState {}

final class BookingStateLoadedList extends BookingState {
  final List<Booking> list;
  BookingStateLoadedList(this.list);
}

final class BookingStateSaved extends BookingState {
  final String message;
  BookingStateSaved(this.message);
}

final class BookingStateError extends BookingState {
  final String message;
  BookingStateError(this.message);
}

