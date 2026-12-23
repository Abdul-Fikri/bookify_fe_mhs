part of 'business_hours_bloc.dart';

abstract class BusinessHoursState {}

class BusinessHoursStateInitial extends BusinessHoursState {}

class BusinessHoursStateLoading extends BusinessHoursState {}

class BusinessHoursStateLoaded extends BusinessHoursState {
  BusinessHoursStateLoaded(this.hours);
  final List<BusinessHours> hours;
}

class BusinessHoursStateSaved extends BusinessHoursState {
  BusinessHoursStateSaved(this.message);
  final String message;
}

class BusinessHoursStateError extends BusinessHoursState {
  BusinessHoursStateError(this.message);
  final String message;
}
