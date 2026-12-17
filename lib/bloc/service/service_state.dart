part of 'service_bloc.dart';

abstract class ServiceState {}

class ServiceStateInitial extends ServiceState {}

class ServiceStateLoading extends ServiceState {}

class ServiceStateError extends ServiceState {
  ServiceStateError(this.message);

  final String message;
}
