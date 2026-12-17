part of 'booking_bloc.dart';

abstract class BookingState {}

class BookingStateInitial extends BookingState {}

class BookingStateLoading extends BookingState {}

class BookingStateError extends BookingState {
  BookingStateError(this.message);

  final String message;
}
