part of 'business_bloc.dart';

abstract class BusinessState {}

class BusinessStateInitial extends BusinessState {}

class BusinessStateLoading extends BusinessState {}

class BusinessStateLoaded extends BusinessState {
  BusinessStateLoaded(this.result);

  final PaginatedResponse<Business> result;
}

class BusinessStateError extends BusinessState {
  BusinessStateError(this.message);

  final String message;
}
