part of 'business_hours_bloc.dart';

abstract class BusinessHoursEvent {}

class BusinessHoursEventLoad extends BusinessHoursEvent {
  BusinessHoursEventLoad({required this.businessId});
  final int businessId;
}

class BusinessHoursEventSave extends BusinessHoursEvent {
  BusinessHoursEventSave({required this.businessId, required this.hours});
  final int businessId;
  final List<BusinessHours> hours;
}
