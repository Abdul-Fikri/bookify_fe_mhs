part of 'business_bloc.dart';

abstract class BusinessState {}

class BusinessStateInitial extends BusinessState {}

class BusinessStateLoading extends BusinessState {}

class BusinessStateLoaded extends BusinessState {
  BusinessStateLoaded(this.result);

  final PaginatedResponse<Business> result;
}

class BusinessStateLoadDetail extends BusinessState {
  final Business business;

  BusinessStateLoadDetail(this.business);

}

class BusinessStateSaved extends BusinessState {
  final String message;

  BusinessStateSaved(this.message);
}

class BusinessStateUpdated extends BusinessState {
  final Business business;

  BusinessStateUpdated(this.business);
}

class BusinessStateDeleted extends BusinessState {
  final String message;

  BusinessStateDeleted(this.message);
}

class BusinessStateError extends BusinessState {
  BusinessStateError(this.message);

  final String message;
}
