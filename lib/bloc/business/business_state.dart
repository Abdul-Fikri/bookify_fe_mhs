part of 'business_bloc.dart';

abstract class BusinessState {}

class BusinessStateInitial extends BusinessState {}

class BusinessStateLoading extends BusinessState {}

class BusinessStateError extends BusinessState {
  BusinessStateError(this.message);

  final String message;
}
