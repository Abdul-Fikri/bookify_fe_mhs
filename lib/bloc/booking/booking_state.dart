part of 'booking_bloc.dart';

abstract class BookingState {}

class BookingStateInitial extends BookingState {}

class BookingStateLoading extends BookingState {}

final class BookingStateLoadedList extends BookingState {
  final List<Booking> list;
  BookingStateLoadedList(this.list);
}

final class BookingStateLoadedDetail extends BookingState {
  final Booking booking;
  BookingStateLoadedDetail(this.booking);
}

final class BookingStateLoadedBusinessList extends BookingState {
  final int businessId;
  final List<Booking> list;
  BookingStateLoadedBusinessList({
    required this.businessId,
    required this.list,
  });
}

final class BookingStateLoadedBusinessDetail extends BookingState {
  final int businessId;
  final Booking booking;
  BookingStateLoadedBusinessDetail({
    required this.businessId,
    required this.booking,
  });
}

final class BookingStateSaved extends BookingState {
  final String message;
  BookingStateSaved(this.message);
}

final class BookingStateError extends BookingState {
  final String message;
  BookingStateError(this.message);
}

