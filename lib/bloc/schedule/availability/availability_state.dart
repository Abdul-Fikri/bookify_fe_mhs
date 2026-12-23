part of 'availability_bloc.dart';

abstract class AvailabilityState {}

class AvailabilityStateInitial extends AvailabilityState {}

class AvailabilityStateLoading extends AvailabilityState {}

class AvailabilityStateLoaded extends AvailabilityState {
  AvailabilityStateLoaded(this.slots);

  final List<String> slots;
}

class AvailabilityStateError extends AvailabilityState {
  AvailabilityStateError(this.message);

  final String message;
}
