part of 'availability_bloc.dart';

abstract class AvailabilityEvent {}

class AvailabilityEventLoad extends AvailabilityEvent {
  AvailabilityEventLoad({
    required this.businessId,
    required this.serviceId,
    required this.date,
  });

  final int businessId;
  final int serviceId;
  final String date;
}
